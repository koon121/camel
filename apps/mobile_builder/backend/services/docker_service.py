"""Docker container management service.

Manages building and running projects in isolated Docker containers
with resource limits, timeouts, and network isolation.
"""

from __future__ import annotations

import asyncio
import logging
from typing import Optional

from ..config import settings
from ..models.schemas import ProjectStatus
from .project_service import project_service

logger = logging.getLogger(__name__)


class DockerService:
    """Manages Docker containers for project builds and runs."""

    def __init__(self) -> None:
        self._client = None
        self._running_containers: dict[str, list[str]] = {}

    def _get_client(self):
        """Lazy-initialize Docker client."""
        if self._client is None:
            try:
                import docker
                self._client = docker.from_env()
                self._client.ping()
                logger.info("Docker client connected successfully")
            except Exception as e:
                logger.warning(f"Docker not available: {e}")
                self._client = None
        return self._client

    @property
    def is_available(self) -> bool:
        """Check if Docker daemon is accessible."""
        client = self._get_client()
        if client is None:
            return False
        try:
            client.ping()
            return True
        except Exception:
            self._client = None
            return False

    # ── Build ──────────────────────────────────────────────────────

    async def build_project(self, project_name: str) -> dict:
        """Build Docker images for a project.

        Returns dict with 'success', 'stdout', 'stderr' keys.
        """
        project_dir = project_service.get_project_dir(project_name)
        if project_dir is None:
            return {
                "success": False,
                "stdout": "",
                "stderr": f"Project '{project_name}' not found",
            }

        project_service.update_status(project_name, ProjectStatus.BUILDING)

        # Use docker-compose build via subprocess for simplicity
        try:
            proc = await asyncio.create_subprocess_exec(
                "docker", "compose", "build", "--no-cache",
                cwd=str(project_dir),
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE,
            )

            try:
                stdout_bytes, stderr_bytes = await asyncio.wait_for(
                    proc.communicate(),
                    timeout=120,  # 2 min build timeout
                )
            except asyncio.TimeoutError:
                proc.kill()
                project_service.update_status(
                    project_name, ProjectStatus.ERROR
                )
                return {
                    "success": False,
                    "stdout": "",
                    "stderr": "Build timed out after 120 seconds",
                }

            stdout = stdout_bytes.decode("utf-8", errors="replace")
            stderr = stderr_bytes.decode("utf-8", errors="replace")

            if proc.returncode == 0:
                project_service.update_status(
                    project_name, ProjectStatus.BUILT
                )
                return {
                    "success": True,
                    "stdout": stdout,
                    "stderr": stderr,
                }
            else:
                project_service.update_status(
                    project_name, ProjectStatus.ERROR
                )
                return {
                    "success": False,
                    "stdout": stdout,
                    "stderr": stderr,
                }

        except FileNotFoundError:
            project_service.update_status(project_name, ProjectStatus.ERROR)
            return {
                "success": False,
                "stdout": "",
                "stderr": (
                    "docker compose not found. "
                    "Please install Docker and Docker Compose."
                ),
            }
        except Exception as e:
            project_service.update_status(project_name, ProjectStatus.ERROR)
            return {
                "success": False,
                "stdout": "",
                "stderr": str(e),
            }

    # ── Run ────────────────────────────────────────────────────────

    async def run_project(self, project_name: str) -> dict:
        """Start Docker containers for a project.

        Returns dict with 'success', 'stdout', 'stderr' keys.
        """
        project_dir = project_service.get_project_dir(project_name)
        if project_dir is None:
            return {
                "success": False,
                "stdout": "",
                "stderr": f"Project '{project_name}' not found",
            }

        # Stop existing containers first
        await self.stop_project(project_name)

        try:
            proc = await asyncio.create_subprocess_exec(
                "docker", "compose", "up", "-d",
                "--force-recreate",
                cwd=str(project_dir),
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE,
            )

            try:
                stdout_bytes, stderr_bytes = await asyncio.wait_for(
                    proc.communicate(),
                    timeout=60,
                )
            except asyncio.TimeoutError:
                proc.kill()
                project_service.update_status(
                    project_name, ProjectStatus.ERROR
                )
                return {
                    "success": False,
                    "stdout": "",
                    "stderr": "Run timed out after 60 seconds",
                }

            stdout = stdout_bytes.decode("utf-8", errors="replace")
            stderr = stderr_bytes.decode("utf-8", errors="replace")

            if proc.returncode == 0:
                project_service.update_status(
                    project_name, ProjectStatus.RUNNING
                )
                project_info = project_service.get_project(project_name)
                return {
                    "success": True,
                    "stdout": stdout,
                    "stderr": stderr,
                    "preview_url": (
                        project_info.preview_url if project_info else None
                    ),
                }
            else:
                project_service.update_status(
                    project_name, ProjectStatus.ERROR
                )
                return {
                    "success": False,
                    "stdout": stdout,
                    "stderr": stderr,
                }

        except FileNotFoundError:
            return {
                "success": False,
                "stdout": "",
                "stderr": (
                    "docker compose not found. "
                    "Please install Docker and Docker Compose."
                ),
            }
        except Exception as e:
            project_service.update_status(project_name, ProjectStatus.ERROR)
            return {
                "success": False,
                "stdout": "",
                "stderr": str(e),
            }

    # ── Stop ───────────────────────────────────────────────────────

    async def stop_project(self, project_name: str) -> dict:
        """Stop Docker containers for a project."""
        project_dir = project_service.get_project_dir(project_name)
        if project_dir is None:
            return {
                "success": False,
                "stdout": "",
                "stderr": f"Project '{project_name}' not found",
            }

        try:
            proc = await asyncio.create_subprocess_exec(
                "docker", "compose", "down", "--remove-orphans",
                cwd=str(project_dir),
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE,
            )

            stdout_bytes, stderr_bytes = await asyncio.wait_for(
                proc.communicate(),
                timeout=30,
            )

            stdout = stdout_bytes.decode("utf-8", errors="replace")
            stderr = stderr_bytes.decode("utf-8", errors="replace")

            project_service.update_status(
                project_name, ProjectStatus.STOPPED
            )

            return {
                "success": True,
                "stdout": stdout,
                "stderr": stderr,
            }

        except Exception as e:
            return {
                "success": False,
                "stdout": "",
                "stderr": str(e),
            }

    # ── Execute Command in Container ───────────────────────────────

    async def exec_command(
        self,
        project_name: str,
        command: str,
        service: str = "backend",
    ) -> dict:
        """Execute a command inside a project's container.

        Enforces timeout from settings.
        """
        project_dir = project_service.get_project_dir(project_name)
        if project_dir is None:
            return {
                "success": False,
                "stdout": "",
                "stderr": f"Project '{project_name}' not found",
            }

        try:
            proc = await asyncio.create_subprocess_exec(
                "docker", "compose", "exec", "-T",
                service, "sh", "-c", command,
                cwd=str(project_dir),
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE,
            )

            try:
                stdout_bytes, stderr_bytes = await asyncio.wait_for(
                    proc.communicate(),
                    timeout=settings.container_timeout,
                )
            except asyncio.TimeoutError:
                proc.kill()
                return {
                    "success": False,
                    "stdout": "",
                    "stderr": (
                        f"Command timed out after "
                        f"{settings.container_timeout}s"
                    ),
                }

            stdout = stdout_bytes.decode("utf-8", errors="replace")
            stderr = stderr_bytes.decode("utf-8", errors="replace")

            return {
                "success": proc.returncode == 0,
                "stdout": stdout,
                "stderr": stderr,
            }

        except Exception as e:
            return {
                "success": False,
                "stdout": "",
                "stderr": str(e),
            }

    # ── Sandbox Execute (no Docker) ────────────────────────────────

    async def sandbox_exec(
        self,
        command: str,
        cwd: Optional[str] = None,
    ) -> dict:
        """Execute a sandboxed command locally (fallback when Docker
        is not available). Only allows safe commands.

        This is the MVP fallback — in production, always use Docker.
        """
        # Whitelist of safe command prefixes
        safe_prefixes = [
            "python", "python3", "node", "npm", "pip", "ls", "cat",
            "echo", "pwd", "which", "env", "date",
        ]

        cmd_base = command.strip().split()[0] if command.strip() else ""
        if cmd_base not in safe_prefixes:
            return {
                "success": False,
                "stdout": "",
                "stderr": (
                    f"Command '{cmd_base}' is not allowed in sandbox mode. "
                    f"Allowed: {', '.join(safe_prefixes)}"
                ),
            }

        try:
            proc = await asyncio.create_subprocess_shell(
                command,
                cwd=cwd,
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE,
            )

            try:
                stdout_bytes, stderr_bytes = await asyncio.wait_for(
                    proc.communicate(),
                    timeout=settings.container_timeout,
                )
            except asyncio.TimeoutError:
                proc.kill()
                return {
                    "success": False,
                    "stdout": "",
                    "stderr": (
                        f"Command timed out after "
                        f"{settings.container_timeout}s"
                    ),
                }

            return {
                "success": proc.returncode == 0,
                "stdout": stdout_bytes.decode("utf-8", errors="replace"),
                "stderr": stderr_bytes.decode("utf-8", errors="replace"),
            }

        except Exception as e:
            return {
                "success": False,
                "stdout": "",
                "stderr": str(e),
            }


# Singleton instance
docker_service = DockerService()

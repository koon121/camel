"""Project lifecycle management service."""

from __future__ import annotations

import json
import shutil
from datetime import datetime, timezone
from pathlib import Path
from typing import Optional

from ..config import settings
from ..models.schemas import ProjectInfo, ProjectStatus, TemplateType


class ProjectService:
    """Manages project creation, listing, and deletion."""

    def __init__(self) -> None:
        self._base_dir = settings.projects_path
        self._templates_dir = settings.templates_path
        self._port_counter_file = self._base_dir / ".port_counter"

    # ── Port Allocation ────────────────────────────────────────────

    def _next_port_pair(self) -> tuple[int, int]:
        """Allocate the next available port pair (frontend, backend)."""
        if self._port_counter_file.exists():
            current = int(self._port_counter_file.read_text().strip())
        else:
            current = settings.port_range_start

        frontend_port = current
        backend_port = current + 1
        next_val = current + 2

        if next_val >= settings.port_range_end:
            next_val = settings.port_range_start

        self._port_counter_file.write_text(str(next_val))
        return frontend_port, backend_port

    # ── Metadata ───────────────────────────────────────────────────

    def _meta_path(self, project_dir: Path) -> Path:
        return project_dir / "project.json"

    def _read_meta(self, project_dir: Path) -> dict:
        meta_file = self._meta_path(project_dir)
        if meta_file.exists():
            return json.loads(meta_file.read_text())
        return {}

    def _write_meta(self, project_dir: Path, meta: dict) -> None:
        self._meta_path(project_dir).write_text(
            json.dumps(meta, indent=2, ensure_ascii=False)
        )

    def _to_project_info(self, meta: dict) -> ProjectInfo:
        host = settings.host if settings.host != "0.0.0.0" else "localhost"
        frontend_port = meta.get("frontend_port")
        preview_url = (
            f"http://{host}:{frontend_port}"
            if frontend_port and meta.get("status") == ProjectStatus.RUNNING
            else None
        )
        return ProjectInfo(
            name=meta["name"],
            template=meta.get("template", "react_fastapi"),
            description=meta.get("description", ""),
            status=ProjectStatus(meta.get("status", "created")),
            created_at=meta.get("created_at", ""),
            preview_url=preview_url,
            frontend_port=frontend_port,
            backend_port=meta.get("backend_port"),
        )

    # ── CRUD ───────────────────────────────────────────────────────

    def create_project(
        self,
        name: str,
        template: TemplateType = TemplateType.REACT_FASTAPI,
        description: str = "",
    ) -> ProjectInfo:
        """Create a new project from a template."""
        project_dir = self._base_dir / name
        if project_dir.exists():
            raise ValueError(f"Project '{name}' already exists")

        # Copy template
        template_dir = self._templates_dir / template.value
        if not template_dir.exists():
            raise FileNotFoundError(
                f"Template '{template.value}' not found at {template_dir}"
            )

        shutil.copytree(template_dir, project_dir)

        # Allocate ports
        fe_port, be_port = self._next_port_pair()

        # Update docker-compose with allocated ports
        compose_file = project_dir / "docker-compose.yml"
        if compose_file.exists():
            content = compose_file.read_text()
            content = content.replace("{{FRONTEND_PORT}}", str(fe_port))
            content = content.replace("{{BACKEND_PORT}}", str(be_port))
            content = content.replace("{{PROJECT_NAME}}", name)
            compose_file.write_text(content)

        # Write metadata
        meta = {
            "name": name,
            "template": template.value,
            "description": description,
            "status": ProjectStatus.CREATED.value,
            "created_at": datetime.now(timezone.utc).isoformat(),
            "frontend_port": fe_port,
            "backend_port": be_port,
        }
        self._write_meta(project_dir, meta)

        return self._to_project_info(meta)

    def list_projects(self) -> list[ProjectInfo]:
        """List all projects."""
        projects: list[ProjectInfo] = []
        for item in sorted(self._base_dir.iterdir()):
            if item.is_dir() and not item.name.startswith("."):
                meta = self._read_meta(item)
                if meta:
                    projects.append(self._to_project_info(meta))
        return projects

    def get_project(self, name: str) -> Optional[ProjectInfo]:
        """Get a single project by name."""
        project_dir = self._base_dir / name
        if not project_dir.exists():
            return None
        meta = self._read_meta(project_dir)
        if not meta:
            return None
        return self._to_project_info(meta)

    def update_status(self, name: str, status: ProjectStatus) -> None:
        """Update project status."""
        project_dir = self._base_dir / name
        meta = self._read_meta(project_dir)
        meta["status"] = status.value
        self._write_meta(project_dir, meta)

    def delete_project(self, name: str) -> bool:
        """Delete a project and its files."""
        project_dir = self._base_dir / name
        if not project_dir.exists():
            return False
        shutil.rmtree(project_dir)
        return True

    def get_project_dir(self, name: str) -> Optional[Path]:
        """Get the directory path for a project."""
        project_dir = self._base_dir / name
        if project_dir.exists():
            return project_dir
        return None


# Singleton instance
project_service = ProjectService()

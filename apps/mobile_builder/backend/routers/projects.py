"""Project management API endpoints."""

from __future__ import annotations

from fastapi import APIRouter, HTTPException

from ..models.schemas import (
    CommandResponse,
    ProjectBuildRequest,
    ProjectCreateRequest,
    ProjectDeleteRequest,
    ProjectListResponse,
    ProjectRunRequest,
    ProjectStatus,
    TerminalCommandRequest,
)
from ..services.docker_service import docker_service
from ..services.project_service import project_service

router = APIRouter(prefix="/projects", tags=["projects"])


@router.post("/create", response_model=CommandResponse)
async def create_project(req: ProjectCreateRequest) -> CommandResponse:
    """Create a new project from a template."""
    try:
        project = project_service.create_project(
            name=req.name,
            template=req.template,
            description=req.description,
        )
        return CommandResponse(
            success=True,
            message=f"Project '{req.name}' created successfully",
            project=project,
        )
    except ValueError as e:
        raise HTTPException(status_code=409, detail=str(e))
    except FileNotFoundError as e:
        raise HTTPException(status_code=404, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/build", response_model=CommandResponse)
async def build_project(req: ProjectBuildRequest) -> CommandResponse:
    """Build a project's Docker images."""
    project = project_service.get_project(req.name)
    if project is None:
        raise HTTPException(
            status_code=404, detail=f"Project '{req.name}' not found"
        )

    result = await docker_service.build_project(req.name)

    return CommandResponse(
        success=result["success"],
        message=(
            f"Project '{req.name}' built successfully"
            if result["success"]
            else f"Build failed for '{req.name}'"
        ),
        stdout=result.get("stdout", ""),
        stderr=result.get("stderr", ""),
        project=project_service.get_project(req.name),
    )


@router.post("/run", response_model=CommandResponse)
async def run_project(req: ProjectRunRequest) -> CommandResponse:
    """Run a project's Docker containers."""
    project = project_service.get_project(req.name)
    if project is None:
        raise HTTPException(
            status_code=404, detail=f"Project '{req.name}' not found"
        )

    result = await docker_service.run_project(req.name)

    updated_project = project_service.get_project(req.name)
    return CommandResponse(
        success=result["success"],
        message=(
            f"Project '{req.name}' is running"
            if result["success"]
            else f"Failed to run '{req.name}'"
        ),
        stdout=result.get("stdout", ""),
        stderr=result.get("stderr", ""),
        project=updated_project,
        data=(
            {"preview_url": result.get("preview_url")}
            if result.get("preview_url")
            else None
        ),
    )


@router.get("/list", response_model=ProjectListResponse)
async def list_projects() -> ProjectListResponse:
    """List all projects."""
    projects = project_service.list_projects()
    return ProjectListResponse(
        projects=projects,
        total=len(projects),
    )


@router.post("/delete", response_model=CommandResponse)
async def delete_project(req: ProjectDeleteRequest) -> CommandResponse:
    """Delete a project and its containers."""
    project = project_service.get_project(req.name)
    if project is None:
        raise HTTPException(
            status_code=404, detail=f"Project '{req.name}' not found"
        )

    # Stop containers first
    if project.status == ProjectStatus.RUNNING:
        await docker_service.stop_project(req.name)

    deleted = project_service.delete_project(req.name)
    return CommandResponse(
        success=deleted,
        message=(
            f"Project '{req.name}' deleted"
            if deleted
            else f"Failed to delete '{req.name}'"
        ),
    )


@router.post("/stop", response_model=CommandResponse)
async def stop_project(req: ProjectRunRequest) -> CommandResponse:
    """Stop a running project."""
    project = project_service.get_project(req.name)
    if project is None:
        raise HTTPException(
            status_code=404, detail=f"Project '{req.name}' not found"
        )

    result = await docker_service.stop_project(req.name)
    return CommandResponse(
        success=result["success"],
        message=(
            f"Project '{req.name}' stopped"
            if result["success"]
            else f"Failed to stop '{req.name}'"
        ),
        stdout=result.get("stdout", ""),
        stderr=result.get("stderr", ""),
        project=project_service.get_project(req.name),
    )


@router.post("/exec", response_model=CommandResponse)
async def exec_command(req: TerminalCommandRequest) -> CommandResponse:
    """Execute a command in a project container or sandbox."""
    if req.project_name:
        project = project_service.get_project(req.project_name)
        if project is None:
            raise HTTPException(
                status_code=404,
                detail=f"Project '{req.project_name}' not found",
            )

        if project.status == ProjectStatus.RUNNING:
            result = await docker_service.exec_command(
                req.project_name, req.command
            )
        else:
            project_dir = project_service.get_project_dir(req.project_name)
            result = await docker_service.sandbox_exec(
                req.command,
                cwd=str(project_dir) if project_dir else None,
            )
    else:
        result = await docker_service.sandbox_exec(req.command)

    return CommandResponse(
        success=result["success"],
        message="Command executed",
        stdout=result.get("stdout", ""),
        stderr=result.get("stderr", ""),
    )

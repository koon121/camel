"""Pydantic schemas for API request/response models."""

from __future__ import annotations

from enum import Enum
from typing import Any, Optional

from pydantic import BaseModel, Field


# ── Enums ──────────────────────────────────────────────────────────────

class ProjectStatus(str, Enum):
    """Status of a project."""
    CREATED = "created"
    BUILDING = "building"
    BUILT = "built"
    RUNNING = "running"
    STOPPED = "stopped"
    ERROR = "error"


class Language(str, Enum):
    """Supported UI languages."""
    AR = "ar"
    EN = "en"


class TemplateType(str, Enum):
    """Available project templates."""
    REACT_FASTAPI = "react_fastapi"


# ── Project Schemas ────────────────────────────────────────────────────

class ProjectCreateRequest(BaseModel):
    """Request to create a new project."""
    name: str = Field(
        ..., min_length=1, max_length=64,
        pattern=r'^[a-zA-Z0-9_-]+$',
        description="Project name (alphanumeric, hyphens, underscores)"
    )
    template: TemplateType = TemplateType.REACT_FASTAPI
    description: str = Field(default="", max_length=256)


class ProjectBuildRequest(BaseModel):
    """Request to build a project."""
    name: str = Field(..., description="Project name to build")


class ProjectRunRequest(BaseModel):
    """Request to run a project."""
    name: str = Field(..., description="Project name to run")


class ProjectDeleteRequest(BaseModel):
    """Request to delete a project."""
    name: str = Field(..., description="Project name to delete")


class ProjectInfo(BaseModel):
    """Information about a project."""
    name: str
    template: str
    description: str
    status: ProjectStatus
    created_at: str
    preview_url: Optional[str] = None
    frontend_port: Optional[int] = None
    backend_port: Optional[int] = None


class ProjectListResponse(BaseModel):
    """Response containing list of projects."""
    projects: list[ProjectInfo]
    total: int


class CommandResponse(BaseModel):
    """Response from a command execution."""
    success: bool
    message: str
    stdout: str = ""
    stderr: str = ""
    project: Optional[ProjectInfo] = None
    data: Optional[dict[str, Any]] = None


# ── AI Schemas ─────────────────────────────────────────────────────────

class AISummarizeRequest(BaseModel):
    """Request to summarize content."""
    content: str = Field(..., min_length=1, max_length=50000)
    language: Language = Language.AR
    project_name: Optional[str] = None


class AIGenerateRequest(BaseModel):
    """Request to generate code."""
    prompt: str = Field(..., min_length=1, max_length=5000)
    language: Language = Language.AR
    project_name: Optional[str] = None
    file_type: str = Field(
        default="python",
        description="Target language: python, javascript, html, css"
    )


class AIExplainRequest(BaseModel):
    """Request to explain code."""
    code: str = Field(..., min_length=1, max_length=50000)
    language: Language = Language.AR
    project_name: Optional[str] = None


class AIResponse(BaseModel):
    """Response from AI assistant."""
    success: bool
    result: str
    language: Language
    tokens_used: int = 0


# ── Terminal Schemas ───────────────────────────────────────────────────

class TerminalCommandRequest(BaseModel):
    """Request to execute a terminal command."""
    command: str = Field(..., min_length=1, max_length=1000)
    project_name: Optional[str] = None

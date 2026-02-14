"""Configuration settings for the Mobile Builder backend."""

from __future__ import annotations

import os
from pathlib import Path

from pydantic import Field
from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    """Application settings loaded from environment variables."""

    # API
    app_title: str = "Mobile Builder API"
    app_version: str = "1.0.0"
    host: str = "0.0.0.0"
    port: int = 8000
    debug: bool = False

    # OpenAI
    openai_api_key: str = Field(default="", alias="OPENAI_API_KEY")
    openai_model: str = Field(default="gpt-4o-mini", alias="OPENAI_MODEL")

    # Docker
    docker_host: str = Field(
        default="unix:///var/run/docker.sock", alias="DOCKER_HOST"
    )
    container_memory_limit: str = "512m"
    container_cpu_quota: int = 50000  # 50% of one CPU
    container_timeout: int = 10  # seconds
    container_network_mode: str = "none"  # network isolated

    # Projects
    projects_dir: str = Field(
        default="/tmp/mobile_builder_projects", alias="PROJECTS_DIR"
    )

    # Port allocation range for project previews
    port_range_start: int = 9000
    port_range_end: int = 9100

    # Security
    api_secret_key: str = Field(default="change-me-in-production", alias="API_SECRET_KEY")

    model_config = {"env_file": ".env", "extra": "ignore"}

    @property
    def projects_path(self) -> Path:
        """Return the projects directory as a Path object."""
        path = Path(self.projects_dir)
        path.mkdir(parents=True, exist_ok=True)
        return path

    @property
    def templates_path(self) -> Path:
        """Return the templates directory as a Path object."""
        return Path(os.path.dirname(__file__)) / "templates"


settings = Settings()

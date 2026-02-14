"""Mobile Builder — FastAPI application entry point.

A production-ready MVP backend for creating, building, and running
full-stack projects (React + FastAPI) in isolated Docker containers,
with an AI assistant (Arabic-first, switchable to English).
"""

from __future__ import annotations

import logging
from contextlib import asynccontextmanager
from pathlib import Path

import uvicorn
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse, JSONResponse
from fastapi.staticfiles import StaticFiles

from .config import settings
from .routers import ai, projects

# ── Logging ────────────────────────────────────────────────────────────

logging.basicConfig(
    level=logging.DEBUG if settings.debug else logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)
logger = logging.getLogger(__name__)


# ── Lifespan ───────────────────────────────────────────────────────────

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application startup and shutdown events."""
    logger.info("Mobile Builder API starting up...")
    logger.info(f"Projects directory: {settings.projects_dir}")
    logger.info(
        f"Port range: {settings.port_range_start}-{settings.port_range_end}"
    )

    # Ensure projects directory exists
    settings.projects_path.mkdir(parents=True, exist_ok=True)

    yield

    logger.info("Mobile Builder API shutting down...")


# ── App ────────────────────────────────────────────────────────────────

app = FastAPI(
    title=settings.app_title,
    version=settings.app_version,
    description=(
        "MVP API for creating, building, and running full-stack projects "
        "in isolated Docker containers with AI assistance."
    ),
    lifespan=lifespan,
)

# CORS — allow all origins for MVP (restrict in production)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Routers ────────────────────────────────────────────────────────────

app.include_router(projects.router, prefix="/api")
app.include_router(ai.router, prefix="/api")


# ── Health Check ───────────────────────────────────────────────────────

@app.get("/api/health")
async def health_check():
    """Health check endpoint."""
    from .services.docker_service import docker_service

    return JSONResponse({
        "status": "healthy",
        "version": settings.app_version,
        "docker_available": docker_service.is_available,
    })


# ── Static Frontend ───────────────────────────────────────────────────

FRONTEND_DIR = Path(__file__).parent.parent / "frontend"

if FRONTEND_DIR.exists():
    app.mount(
        "/static",
        StaticFiles(directory=str(FRONTEND_DIR)),
        name="static",
    )

    @app.get("/")
    async def serve_frontend():
        """Serve the mobile frontend."""
        index_file = FRONTEND_DIR / "index.html"
        if index_file.exists():
            return FileResponse(str(index_file))
        return JSONResponse(
            {"error": "Frontend not found"},
            status_code=404,
        )


# ── Run ────────────────────────────────────────────────────────────────

def main():
    """Run the application with uvicorn."""
    uvicorn.run(
        "apps.mobile_builder.backend.main:app",
        host=settings.host,
        port=settings.port,
        reload=settings.debug,
    )


if __name__ == "__main__":
    main()

"""AI assistant API endpoints."""

from __future__ import annotations

from fastapi import APIRouter

from ..models.schemas import (
    AIExplainRequest,
    AIGenerateRequest,
    AIResponse,
    AISummarizeRequest,
)
from ..services.ai_service import ai_service

router = APIRouter(prefix="/ai", tags=["ai"])


@router.post("/summarize", response_model=AIResponse)
async def summarize(req: AISummarizeRequest) -> AIResponse:
    """Summarize content using AI."""
    return await ai_service.summarize(
        content=req.content,
        language=req.language,
        project_context=req.project_name,
    )


@router.post("/generate", response_model=AIResponse)
async def generate(req: AIGenerateRequest) -> AIResponse:
    """Generate code using AI."""
    return await ai_service.generate(
        prompt=req.prompt,
        language=req.language,
        file_type=req.file_type,
        project_context=req.project_name,
    )


@router.post("/explain", response_model=AIResponse)
async def explain(req: AIExplainRequest) -> AIResponse:
    """Explain code using AI."""
    return await ai_service.explain(
        code=req.code,
        language=req.language,
        project_context=req.project_name,
    )

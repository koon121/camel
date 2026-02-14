"""AI assistant service using OpenAI API.

Provides summarization, code generation, and code explanation
with an Arabic-first personality that can switch to English.
"""

from __future__ import annotations

import logging
from typing import Optional

from ..config import settings
from ..models.schemas import AIResponse, Language

logger = logging.getLogger(__name__)

# ── System Prompts ─────────────────────────────────────────────────────

SYSTEM_PROMPTS = {
    Language.AR: (
        "أنت مساعد برمجة ذكي اسمك 'بنّاء' (Bannaa). "
        "تتحدث العربية بطلاقة وتساعد المطورين في كتابة الكود وشرحه وتلخيصه. "
        "أسلوبك ودود ومهني. تستخدم مصطلحات تقنية عربية عند الإمكان "
        "مع الاحتفاظ بالمصطلحات الإنجليزية التقنية المعروفة. "
        "عند كتابة الكود، اكتب التعليقات بالعربية والكود بالإنجليزية. "
        "كن مختصراً ومفيداً."
    ),
    Language.EN: (
        "You are a smart coding assistant named 'Bannaa' (Builder). "
        "You help developers write, explain, and summarize code. "
        "Your style is friendly and professional. "
        "Be concise and helpful. Provide practical, working code examples."
    ),
}

SUMMARIZE_PROMPT = {
    Language.AR: "لخّص المحتوى التالي بشكل واضح ومختصر:\n\n",
    Language.EN: "Summarize the following content clearly and concisely:\n\n",
}

GENERATE_PROMPT = {
    Language.AR: "اكتب كود {file_type} بناءً على الطلب التالي:\n\n",
    Language.EN: "Write {file_type} code based on the following request:\n\n",
}

EXPLAIN_PROMPT = {
    Language.AR: "اشرح الكود التالي بشكل مبسط وواضح:\n\n",
    Language.EN: "Explain the following code in a simple and clear way:\n\n",
}


class AIService:
    """AI assistant powered by OpenAI API."""

    def __init__(self) -> None:
        self._client = None

    def _get_client(self):
        """Lazy-initialize OpenAI client."""
        if self._client is None:
            if not settings.openai_api_key:
                raise ValueError(
                    "OPENAI_API_KEY is not set. "
                    "Please set it in your .env file."
                )
            from openai import OpenAI
            self._client = OpenAI(api_key=settings.openai_api_key)
        return self._client

    async def _chat(
        self,
        user_message: str,
        language: Language,
        system_extra: str = "",
    ) -> tuple[str, int]:
        """Send a chat completion request to OpenAI.

        Returns (response_text, tokens_used).
        """
        system_prompt = SYSTEM_PROMPTS[language]
        if system_extra:
            system_prompt += f"\n\n{system_extra}"

        try:
            client = self._get_client()
            response = client.chat.completions.create(
                model=settings.openai_model,
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": user_message},
                ],
                max_tokens=2048,
                temperature=0.7,
            )

            result = response.choices[0].message.content or ""
            tokens = response.usage.total_tokens if response.usage else 0
            return result, tokens

        except Exception as e:
            logger.error(f"OpenAI API error: {e}")
            raise

    # ── Public Methods ─────────────────────────────────────────────

    async def summarize(
        self,
        content: str,
        language: Language = Language.AR,
        project_context: Optional[str] = None,
    ) -> AIResponse:
        """Summarize the given content."""
        prompt = SUMMARIZE_PROMPT[language] + content
        extra = ""
        if project_context:
            extra = f"Project context: {project_context}"

        try:
            result, tokens = await self._chat(prompt, language, extra)
            return AIResponse(
                success=True,
                result=result,
                language=language,
                tokens_used=tokens,
            )
        except ValueError as e:
            return AIResponse(
                success=False,
                result=str(e),
                language=language,
            )
        except Exception as e:
            return AIResponse(
                success=False,
                result=f"AI service error: {e}",
                language=language,
            )

    async def generate(
        self,
        prompt: str,
        language: Language = Language.AR,
        file_type: str = "python",
        project_context: Optional[str] = None,
    ) -> AIResponse:
        """Generate code based on a prompt."""
        full_prompt = (
            GENERATE_PROMPT[language].format(file_type=file_type) + prompt
        )
        extra = ""
        if project_context:
            extra = f"Project context: {project_context}"

        try:
            result, tokens = await self._chat(full_prompt, language, extra)
            return AIResponse(
                success=True,
                result=result,
                language=language,
                tokens_used=tokens,
            )
        except ValueError as e:
            return AIResponse(
                success=False,
                result=str(e),
                language=language,
            )
        except Exception as e:
            return AIResponse(
                success=False,
                result=f"AI service error: {e}",
                language=language,
            )

    async def explain(
        self,
        code: str,
        language: Language = Language.AR,
        project_context: Optional[str] = None,
    ) -> AIResponse:
        """Explain the given code."""
        prompt = EXPLAIN_PROMPT[language] + f"```\n{code}\n```"
        extra = ""
        if project_context:
            extra = f"Project context: {project_context}"

        try:
            result, tokens = await self._chat(prompt, language, extra)
            return AIResponse(
                success=True,
                result=result,
                language=language,
                tokens_used=tokens,
            )
        except ValueError as e:
            return AIResponse(
                success=False,
                result=str(e),
                language=language,
            )
        except Exception as e:
            return AIResponse(
                success=False,
                result=f"AI service error: {e}",
                language=language,
            )


# Singleton instance
ai_service = AIService()

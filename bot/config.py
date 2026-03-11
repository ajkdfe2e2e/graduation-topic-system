import os
from dotenv import load_dotenv

load_dotenv()


class Config:
    # ── Telegram ──────────────────────────────────────────────
    TELEGRAM_BOT_TOKEN: str = os.getenv("TELEGRAM_BOT_TOKEN", "")

    # ── AI 提供商 ─────────────────────────────────────────────
    AI_PROVIDER: str = os.getenv("AI_PROVIDER", "openai")
    AI_API_KEY: str = os.getenv("AI_API_KEY", "")
    AI_MODEL: str = os.getenv("AI_MODEL", "gpt-3.5-turbo")
    AI_BASE_URL: str | None = os.getenv("AI_BASE_URL") or None

    # ── 机器人行为 ────────────────────────────────────────────
    SYSTEM_PROMPT: str = os.getenv(
        "SYSTEM_PROMPT",
        "你是一个友好、聪明的AI助手。请用中文回复用户。",
    )
    MAX_HISTORY: int = int(os.getenv("MAX_HISTORY", "10"))
    MAX_TOKENS: int = int(os.getenv("MAX_TOKENS", "1000"))

    @classmethod
    def validate(cls) -> None:
        """启动时校验必填配置项，提前暴露错误。"""
        if not cls.TELEGRAM_BOT_TOKEN:
            raise ValueError("❌ 缺少 TELEGRAM_BOT_TOKEN，请在 .env 中配置")
        if cls.AI_PROVIDER != "ollama" and not cls.AI_API_KEY:
            raise ValueError(
                f"❌ 缺少 AI_API_KEY，请在 .env 中配置 (当前提供商: {cls.AI_PROVIDER})"
            )


config = Config()

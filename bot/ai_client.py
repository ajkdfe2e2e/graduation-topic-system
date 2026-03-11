"""
AI 客户端模块 — 封装对各 OpenAI 兼容接口的调用。

支持的提供商（通过 .env 配置）：
  • openai   — https://platform.openai.com
  • groq     — https://console.groq.com  (免费高速)
  • ollama   — http://localhost:11434    (本地部署)
  • 其他 OpenAI 兼容 API（设置 AI_BASE_URL 即可）
"""

import logging
from openai import AsyncOpenAI
from bot.config import config

logger = logging.getLogger(__name__)

# ── 根据提供商设置 base_url ────────────────────────────────────
_BASE_URL_MAP = {
    "groq": "https://api.groq.com/openai/v1",
    "ollama": "http://localhost:11434/v1",
}

_base_url = config.AI_BASE_URL or _BASE_URL_MAP.get(config.AI_PROVIDER)
_api_key = config.AI_API_KEY or "ollama"   # ollama 不需要真实 key

_client = AsyncOpenAI(api_key=_api_key, base_url=_base_url)

# ── 每用户对话历史 ─────────────────────────────────────────────
# 格式: { user_id: [{"role": "user"|"assistant", "content": "..."}] }
_histories: dict[int, list[dict]] = {}


def get_history(user_id: int) -> list[dict]:
    return _histories.get(user_id, [])


def add_to_history(user_id: int, role: str, content: str) -> None:
    if user_id not in _histories:
        _histories[user_id] = []
    _histories[user_id].append({"role": role, "content": content})
    # 超出上限时裁剪最早的一轮（保留偶数条，维持问答完整性）
    max_msgs = config.MAX_HISTORY * 2
    if len(_histories[user_id]) > max_msgs:
        _histories[user_id] = _histories[user_id][-max_msgs:]


def clear_history(user_id: int) -> None:
    _histories.pop(user_id, None)


async def chat(user_id: int, user_message: str) -> str:
    """
    发送消息并返回 AI 回复。
    自动维护每个用户的多轮对话历史。
    """
    add_to_history(user_id, "user", user_message)

    messages = [{"role": "system", "content": config.SYSTEM_PROMPT}]
    messages.extend(get_history(user_id))

    try:
        response = await _client.chat.completions.create(
            model=config.AI_MODEL,
            messages=messages,          # type: ignore[arg-type]
            max_tokens=config.MAX_TOKENS,
            temperature=0.7,
        )
        reply = response.choices[0].message.content or "（AI 返回了空内容）"
        add_to_history(user_id, "assistant", reply)
        return reply

    except Exception as exc:
        logger.error("AI API 调用失败: %s", exc)
        # 出错时回滚刚才加入的用户消息，避免污染历史
        if _histories.get(user_id):
            _histories[user_id].pop()
        raise

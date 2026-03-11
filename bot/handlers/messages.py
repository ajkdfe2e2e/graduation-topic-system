"""
消息处理器：处理普通文本消息，调用 AI 并回复。
"""
import logging
from aiogram import Router, F
from aiogram.types import Message
from aiogram.exceptions import TelegramBadRequest

from bot import ai_client

logger = logging.getLogger(__name__)
router = Router()


@router.message(F.text)
async def handle_text(message: Message) -> None:
    """接收用户文本，流转到 AI，将回复发回给用户。"""
    if not message.from_user or not message.text:
        return

    user_id = message.from_user.id
    user_text = message.text.strip()

    # 发送"正在输入"状态，提升体验
    await message.bot.send_chat_action(  # type: ignore[union-attr]
        chat_id=message.chat.id, action="typing"
    )

    try:
        reply = await ai_client.chat(user_id, user_text)
        # 超过 4096 字符时分段发送
        for chunk in _split_message(reply):
            await message.answer(chunk)

    except TelegramBadRequest as exc:
        logger.warning("Telegram 发送失败: %s", exc)
        await message.answer("⚠️ 消息发送失败，请稍后重试。")
    except Exception as exc:
        logger.error("AI 请求异常 (user=%d): %s", user_id, exc)
        await message.answer(
            "😕 AI 暂时无法响应，请检查 API 配置或稍后再试。\n"
            f"错误信息：{type(exc).__name__}"
        )


@router.message(~F.text)
async def handle_non_text(message: Message) -> None:
    """对非文本消息给出友好提示。"""
    await message.answer("🤔 目前我只能处理文字消息，请用文字与我交流吧！")


def _split_message(text: str, limit: int = 4096) -> list[str]:
    """将超长文本按 Telegram 单条消息上限分割。"""
    if len(text) <= limit:
        return [text]
    parts = []
    while text:
        parts.append(text[:limit])
        text = text[limit:]
    return parts

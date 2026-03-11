"""
日志中间件：记录每条消息的用户信息与内容摘要。
"""
import logging
from typing import Any, Awaitable, Callable
from aiogram import BaseMiddleware
from aiogram.types import Message, TelegramObject

logger = logging.getLogger(__name__)


class LoggingMiddleware(BaseMiddleware):
    async def __call__(
        self,
        handler: Callable[[TelegramObject, dict[str, Any]], Awaitable[Any]],
        event: TelegramObject,
        data: dict[str, Any],
    ) -> Any:
        if isinstance(event, Message) and event.from_user:
            user = event.from_user
            text_preview = (event.text or "")[:50]
            logger.info(
                "MSG user_id=%d name=%s text=%r",
                user.id,
                user.full_name,
                text_preview,
            )
        return await handler(event, data)

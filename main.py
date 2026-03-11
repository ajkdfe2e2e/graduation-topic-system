"""
Telegram AI 聊天机器人 — 入口文件
使用 aiogram v3 长轮询模式在本地运行。
"""
import asyncio
import logging
import sys

from aiogram import Bot, Dispatcher
from aiogram.client.default import DefaultBotProperties
from aiogram.enums import ParseMode

from bot.config import config
from bot.handlers import main_router
from bot.middleware import LoggingMiddleware


def setup_logging() -> None:
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
        handlers=[logging.StreamHandler(sys.stdout)],
    )


async def main() -> None:
    setup_logging()
    logger = logging.getLogger(__name__)

    # 校验配置
    try:
        config.validate()
    except ValueError as exc:
        logger.error(str(exc))
        sys.exit(1)

    logger.info("🚀 启动 Telegram AI 机器人...")
    logger.info("   提供商: %s | 模型: %s", config.AI_PROVIDER, config.AI_MODEL)

    # 创建 Bot & Dispatcher
    bot = Bot(
        token=config.TELEGRAM_BOT_TOKEN,
        default=DefaultBotProperties(parse_mode=ParseMode.HTML),
    )
    dp = Dispatcher()

    # 注册中间件
    dp.message.middleware(LoggingMiddleware())

    # 注册路由
    dp.include_router(main_router)

    # 全局错误处理
    @dp.error()
    async def global_error_handler(event, exception) -> bool:
        logger.error("未捕获异常: %s", exception, exc_info=True)
        return True

    # 启动长轮询（本地部署首选）
    logger.info("✅ 机器人已就绪，按 Ctrl+C 停止")
    await dp.start_polling(bot, allowed_updates=dp.resolve_used_update_types())


if __name__ == "__main__":
    asyncio.run(main())

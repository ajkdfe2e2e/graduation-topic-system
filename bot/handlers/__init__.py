from aiogram import Router
from bot.handlers.commands import router as commands_router
from bot.handlers.messages import router as messages_router

# 汇总路由，按优先级顺序 include
main_router = Router()
main_router.include_routers(commands_router, messages_router)

"""
命令处理器：/start  /help  /clear  /about
"""
import logging
from aiogram import Router
from aiogram.filters import CommandStart, Command
from aiogram.types import Message
from aiogram.utils.formatting import Bold, Text, as_list, as_section

from bot import ai_client
from bot.config import config

logger = logging.getLogger(__name__)
router = Router()


@router.message(CommandStart())
async def cmd_start(message: Message) -> None:
    name = message.from_user.first_name if message.from_user else "朋友"
    content = as_list(
        Text("👋 你好，", Bold(name), "！"),
        Text("我是你的 AI 助手，随时准备为你服务。"),
        Text(""),
        as_section(
            Bold("📌 可用命令"),
            as_list(
                Text("/help  — 查看帮助"),
                Text("/clear — 清除对话历史"),
                Text("/about — 关于本机器人"),
                indent=4,
            ),
        ),
        Text(""),
        Text("💬 直接发消息给我开始聊天吧！"),
    )
    await message.answer(**content.as_kwargs())


@router.message(Command("help"))
async def cmd_help(message: Message) -> None:
    content = as_list(
        Bold("🤖 使用帮助"),
        Text(""),
        as_section(
            Bold("命令列表"),
            as_list(
                Text("/start  — 重新开始"),
                Text("/help   — 显示本帮助"),
                Text("/clear  — 清除当前对话历史"),
                Text("/about  — 查看机器人信息"),
                indent=4,
            ),
        ),
        Text(""),
        as_section(
            Bold("使用说明"),
            as_list(
                Text("• 直接发送任意文字，即可与 AI 对话"),
                Text("• AI 会记住本次对话的上下文"),
                Text(f"• 最多保留最近 {config.MAX_HISTORY} 轮对话"),
                Text("• 使用 /clear 可重置对话，开启新话题"),
            ),
        ),
    )
    await message.answer(**content.as_kwargs())


@router.message(Command("clear"))
async def cmd_clear(message: Message) -> None:
    if message.from_user:
        ai_client.clear_history(message.from_user.id)
    await message.answer("🗑️ 对话历史已清除，我们可以开始新的话题了！")


@router.message(Command("about"))
async def cmd_about(message: Message) -> None:
    content = as_list(
        Bold("ℹ️ 关于本机器人"),
        Text(""),
        Text(f"🧠 AI 提供商：{config.AI_PROVIDER}"),
        Text(f"🤖 模型：{config.AI_MODEL}"),
        Text(f"💬 最大历史轮数：{config.MAX_HISTORY}"),
        Text(""),
        Text("🛠️ 基于 aiogram v3 + OpenAI 兼容 API 构建"),
    )
    await message.answer(**content.as_kwargs())

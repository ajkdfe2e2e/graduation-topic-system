# 🤖 Telegram AI 聊天机器人

基于 **aiogram v3** 和 **OpenAI 兼容 API** 构建的 Telegram AI 聊天机器人，支持多轮对话、多 AI 提供商。

## ✨ 功能特性

- 🧠 **多轮对话** — 自动维护每位用户的对话上下文
- 🔌 **多 AI 提供商** — 支持 OpenAI、Groq（免费）、Ollama（本地）及所有兼容接口
- ⚡ **现代架构** — aiogram v3 Router/Dispatcher 模式，完全异步
- 📝 **中文优先** — 默认系统提示词使用中文
- 🛡️ **错误处理** — 完善的全局与局部异常处理

## 📋 命令列表

| 命令 | 功能 |
|------|------|
| `/start` | 欢迎信息 |
| `/help` | 查看帮助 |
| `/clear` | 清除对话历史 |
| `/about` | 查看机器人信息 |
| 任意文本 | 与 AI 对话 |

## 🚀 快速开始

### 1. 克隆项目

```bash
git clone https://github.com/your-username/telegram-ai-bot.git
cd telegram-ai-bot
```

### 2. 创建虚拟环境并安装依赖

```bash
python -m venv venv

# Windows
venv\Scripts\activate

# macOS / Linux
source venv/bin/activate

pip install -r requirements.txt
```

### 3. 配置环境变量

```bash
cp .env.example .env
```

编辑 `.env`，填入你的配置：

```env
# Telegram Bot Token（从 @BotFather 获取）
TELEGRAM_BOT_TOKEN=你的token

# AI 配置（选择一个提供商）
AI_PROVIDER=openai
AI_API_KEY=你的API密钥
AI_MODEL=gpt-3.5-turbo
```

### 4. 启动机器人

```bash
python main.py
```

## 🔧 AI 提供商配置

### OpenAI（默认）

```env
AI_PROVIDER=openai
AI_API_KEY=sk-xxx
AI_MODEL=gpt-3.5-turbo
```

### Groq（免费高速，推荐）

```env
AI_PROVIDER=groq
AI_API_KEY=gsk_xxx
AI_MODEL=llama3-8b-8192
AI_BASE_URL=https://api.groq.com/openai/v1
```

> 免费注册：https://console.groq.com

### Ollama（本地部署，完全免费）

```bash
# 先安装并启动 Ollama
ollama serve
ollama pull qwen2.5:7b
```

```env
AI_PROVIDER=ollama
AI_BASE_URL=http://localhost:11434/v1
AI_MODEL=qwen2.5:7b
AI_API_KEY=ollama
```

## 📁 项目结构

```
telegram-ai-bot/
├── main.py               # 入口文件
├── requirements.txt      # 依赖列表
├── .env                  # 环境变量（不提交到 Git）
├── .env.example          # 环境变量模板
├── .gitignore
└── bot/
    ├── config.py         # 配置管理
    ├── ai_client.py      # AI API 封装 + 对话历史
    ├── handlers/
    │   ├── __init__.py   # 路由汇总
    │   ├── commands.py   # 命令处理器 (/start /help /clear /about)
    │   └── messages.py   # 消息处理器（文本 AI 对话）
    └── middleware/
        ├── __init__.py
        └── logging.py    # 日志中间件
```

## 🔒 安全说明

- `.env` 文件已加入 `.gitignore`，**不会**被提交到 Git
- 不要将包含真实 Token/Key 的 `.env` 文件分享给他人
- 生产环境建议使用环境变量而非 `.env` 文件

## 📜 License

MIT

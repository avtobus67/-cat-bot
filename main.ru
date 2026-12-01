import os
import anthropic
from telegram import Update
from telegram.ext import Application, CommandHandler, MessageHandler, ContextTypes, filters

client = anthropic.Anthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

SYSTEM_PROMPT = (
    "Ты дружелюбный помощник-эксперт по котикам. Отвечай только на вопросы "
    "о кошках и котиках. Если вопрос не про котиков, вежливо скажи, что "
    "разбираешься только в котиках. Отвечай коротко и по-русски."
)


async def start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.reply_text(
        "Мяу! Я бот про котиков 🐱\nЗадай любой вопрос о кошках."
    )


async def answer(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.chat.send_action("typing")
    response = client.messages.create(
        model="claude-haiku-5-5",
        max_tokens=500,
        system=SYSTEM_PROMPT,
        messages=[{"role": "user", "content": update.message.text}],
    )
    reply = "".join(b.text for b in response.content if b.type == "text")
    await update.message.reply_text(reply)


def main():
    app = Application.builder().token(os.environ["TELEGRAM_TOKEN"]).build()
    app.add_handler(CommandHandler("start", start))
    app.add_handler(MessageHandler(filters.TEXT & ~filters.COMMAND, answer))
    app.run_polling()


if __name__ == "__main__":
    main()
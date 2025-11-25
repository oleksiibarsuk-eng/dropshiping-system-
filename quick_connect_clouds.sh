#!/bin/bash
# Скрипт для быстрого открытия Cursor с инструкциями

echo "🚀 Открываю Cursor..."
echo ""
echo "После открытия Cursor выполните следующие шаги:"
echo ""
echo "📋 CURSOR CLOUD:"
echo "  1. Нажмите Cmd+Shift+P"
echo "  2. Введите: Cursor: Sign In"
echo "  3. Следуйте инструкциям"
echo ""
echo "📋 CODEX:"
echo "  1. Нажмите Cmd+Shift+X"
echo "  2. Найдите: Codex"
echo "  3. Нажмите Install на расширении от OpenAI"
echo "  4. После установки нажмите на иконку Codex в боковой панели"
echo "  5. Войдите через ChatGPT аккаунт"
echo ""
echo "⏳ Открываю Cursor через 3 секунды..."
sleep 3

# Открываем Cursor
if [ -d "/Applications/Cursor.app" ]; then
    open -a Cursor .
elif command -v cursor >/dev/null 2>&1; then
    cursor .
else
    echo "❌ Cursor не найден"
    exit 1
fi

echo "✅ Cursor открыт!"

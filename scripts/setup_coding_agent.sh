#!/bin/bash

# Скрипт установки и настройки Coding Agent с GPT-5.1
# Основано на примере из OpenAI Cookbook

set -e

echo "🚀 Установка Coding Agent с GPT-5.1"
echo "===================================="

# Проверка Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 не найден. Пожалуйста, установите Python 3.8 или выше."
    exit 1
fi

PYTHON_VERSION=$(python3 --version | cut -d' ' -f2 | cut -d'.' -f1,2)
echo "✅ Python версия: $PYTHON_VERSION"

# Проверка pip
if ! command -v pip3 &> /dev/null; then
    echo "❌ pip3 не найден. Устанавливаю pip..."
    python3 -m ensurepip --upgrade
fi

# Создание виртуального окружения (опционально)
if [ ! -d "venv" ]; then
    echo "📦 Создание виртуального окружения..."
    python3 -m venv venv
fi

# Активация виртуального окружения
if [ -d "venv" ]; then
    echo "🔧 Активация виртуального окружения..."
    source venv/bin/activate
fi

# Установка зависимостей
echo "📥 Установка зависимостей из requirements.txt..."
pip install --upgrade pip
pip install -r requirements.txt

# Проверка OPENAI_API_KEY
if [ -z "$OPENAI_API_KEY" ]; then
    echo "⚠️  OPENAI_API_KEY не установлен в переменных окружения"
    echo ""
    echo "Для установки ключа:"
    echo "1. Экспортируйте переменную: export OPENAI_API_KEY='sk-...'"
    echo "2. Или добавьте в .env файл: OPENAI_API_KEY=sk-..."
    echo ""
    echo "Вы можете использовать скрипт: scripts/add_openai_key_to_bitwarden.sh"
    echo ""
    read -p "Продолжить установку? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    echo "✅ OPENAI_API_KEY найден"
fi

# Создание директории для workspace (если нужно)
WORKSPACE_DIR="coding-agent-workspace"
if [ ! -d "$WORKSPACE_DIR" ]; then
    echo "📁 Создание директории для workspace..."
    mkdir -p "$WORKSPACE_DIR"
    echo "# Coding Agent Workspace" > "$WORKSPACE_DIR/README.md"
    echo "Эта директория используется coding agent для создания и редактирования проектов." >> "$WORKSPACE_DIR/README.md"
fi

# Делаем скрипт исполняемым
chmod +x scripts/coding_agent.py

echo ""
echo "✅ Установка завершена!"
echo ""
echo "Использование:"
echo "  python3 scripts/coding_agent.py 'Создай простое React приложение'"
echo ""
echo "Или с опциями:"
echo "  python3 scripts/coding_agent.py 'Задача' --workspace ./my-workspace --model gpt-5.1"
echo ""
echo "Для автоматического подтверждения shell команд:"
echo "  export SHELL_AUTO_APPROVE=1"
echo ""


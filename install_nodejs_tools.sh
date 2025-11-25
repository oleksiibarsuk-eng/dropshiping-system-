#!/bin/bash
# Скрипт для установки инструментов после установки Node.js
# Использование: ./install_nodejs_tools.sh

set -e

echo "🔧 Установка инструментов Node.js экосистемы"
echo "=========================================="
echo

# Проверка Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js не установлен!"
    echo
    echo "Установите Node.js:"
    echo "1. Перейдите на https://nodejs.org/"
    echo "2. Скачайте LTS версию для macOS"
    echo "3. Установите через .pkg файл"
    echo "4. Затем запустите этот скрипт снова"
    exit 1
fi

echo "✅ Node.js установлен: $(node --version)"
echo "✅ npm установлен: $(npm --version)"
echo

# Установка pnpm
echo "📦 Установка pnpm..."
if command -v pnpm &> /dev/null; then
    echo "✅ pnpm уже установлен: $(pnpm --version)"
else
    npm install -g pnpm
    echo "✅ pnpm установлен: $(pnpm --version)"
fi
echo

# Установка Supabase CLI
echo "📦 Установка Supabase CLI..."
if command -v supabase &> /dev/null; then
    echo "✅ Supabase CLI уже установлен: $(supabase --version)"
else
    npm install -g supabase
    echo "✅ Supabase CLI установлен: $(supabase --version)"
fi
echo

# Установка зависимостей проекта
echo "📦 Установка зависимостей проекта..."
if [ -f "package.json" ]; then
    pnpm install
    echo "✅ Node.js зависимости установлены"
else
    echo "⚠️  package.json не найден"
fi
echo

echo "=========================================="
echo "✅ Все инструменты установлены!"
echo
echo "Следующие шаги:"
echo "1. Разблокируйте Bitwarden: export BW_SESSION=\$(bw unlock --raw)"
echo "2. Синхронизируйте .env: make sync-env"
echo "3. Проверьте готовность: make check"
echo
echo "🤖 После развертывания AI Router вы сможете использовать:"
echo "   - Ollama (бесплатно): llama3.1, codellama"
echo "   - DeepSeek (дешево): deepseek-chat-v3, deepseek-coder-v3"
echo "   - GPT-5.1 (премиум): для архитектурных задач"
echo "   См. DEPLOY_AI_ROUTER.md для инструкций"

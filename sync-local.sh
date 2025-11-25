#!/bin/bash

# Скрипт синхронизации локального проекта
# Обновляет зависимости и проверяет состояние

set -e  # Остановиться при ошибке

echo "🔄 Синхронизация локального проекта..."
echo ""

# Цвета для вывода
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Определить директорию проекта
PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$PROJECT_DIR"

echo -e "${BLUE}📍 Рабочая директория: $PROJECT_DIR${NC}"
echo ""

# 1. Проверить git статус
echo -e "${BLUE}1️⃣ Проверка Git статуса...${NC}"
if [ -d .git ]; then
    git status --short
    echo ""

    # Проверить есть ли uncommitted changes
    if ! git diff-index --quiet HEAD -- 2>/dev/null; then
        echo -e "${YELLOW}⚠️  Есть несохраненные изменения${NC}"
    else
        echo -e "${GREEN}✅ Нет несохраненных изменений${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  Не является git репозиторием${NC}"
fi
echo ""

# 2. Проверить Node.js
echo -e "${BLUE}2️⃣ Проверка Node.js...${NC}"
if command -v node >/dev/null 2>&1; then
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✅ Node.js установлен: $NODE_VERSION${NC}"
else
    echo -e "${YELLOW}⚠️  Node.js не найден${NC}"
    echo "   Установите: см. INSTALL_NODEJS.md"
fi
echo ""

# 3. Проверить npm
echo -e "${BLUE}3️⃣ Проверка npm...${NC}"
if command -v npm >/dev/null 2>&1; then
    NPM_VERSION=$(npm --version)
    echo -e "${GREEN}✅ npm установлен: $NPM_VERSION${NC}"
else
    echo -e "${YELLOW}⚠️  npm не найден${NC}"
fi
echo ""

# 4. Синхронизировать корневые зависимости
echo -e "${BLUE}4️⃣ Синхронизация корневых зависимостей...${NC}"
if [ -f package.json ]; then
    if [ -d node_modules ]; then
        echo "📦 node_modules существует"
        echo "🔄 Обновление зависимостей..."
        npm install
    else
        echo "📦 node_modules не найден"
        echo "⬇️  Установка зависимостей..."
        npm install
    fi
    echo -e "${GREEN}✅ Корневые зависимости синхронизированы${NC}"
else
    echo -e "${YELLOW}⚠️  package.json не найден в корне${NC}"
fi
echo ""

# 5. Синхронизировать web dashboard
echo -e "${BLUE}5️⃣ Синхронизация web dashboard...${NC}"
if [ -d web ] && [ -f web/package.json ]; then
    cd web
    if [ -d node_modules ]; then
        echo "📦 web/node_modules существует"
        echo "🔄 Обновление зависимостей..."
        npm install
    else
        echo "📦 web/node_modules не найден"
        echo "⬇️  Установка зависимостей..."
        npm install
    fi
    cd ..
    echo -e "${GREEN}✅ Web dashboard синхронизирован${NC}"
else
    echo -e "${YELLOW}⚠️  Директория web/ не найдена${NC}"
fi
echo ""

# 6. Проверить .env файлы
echo -e "${BLUE}6️⃣ Проверка .env файлов...${NC}"
if [ -f .env ]; then
    echo -e "${GREEN}✅ .env найден в корне${NC}"
else
    if [ -f .env.example ]; then
        echo -e "${YELLOW}⚠️  .env не найден, но есть .env.example${NC}"
        echo "   Создайте: cp .env.example .env"
    else
        echo -e "${YELLOW}⚠️  .env файлы не найдены${NC}"
    fi
fi

if [ -f web/.env.local ]; then
    echo -e "${GREEN}✅ web/.env.local найден${NC}"
else
    if [ -f web/.env.local.example ]; then
        echo -e "${YELLOW}⚠️  web/.env.local не найден, но есть .env.local.example${NC}"
        echo "   Создайте: cd web && cp .env.local.example .env.local"
    else
        echo -e "${YELLOW}⚠️  web/.env.local файлы не найдены${NC}"
    fi
fi
echo ""

# 7. Проверить security
echo -e "${BLUE}7️⃣ Проверка безопасности...${NC}"
if command -v npm >/dev/null 2>&1; then
    echo "🔐 Запуск npm audit..."
    npm audit --production || true
    echo ""
    if [ -d web ]; then
        echo "🔐 Запуск npm audit для web..."
        cd web && npm audit --production || true && cd ..
    fi
    echo -e "${GREEN}✅ Проверка безопасности завершена${NC}"
else
    echo -e "${YELLOW}⚠️  npm не найден, пропуск audit${NC}"
fi
echo ""

# 8. Проверить доступные команды
echo -e "${BLUE}8️⃣ Доступные команды:${NC}"
if [ -f Makefile ]; then
    echo -e "${GREEN}✅ Makefile найден${NC}"
    echo ""
    echo "📋 Основные команды:"
    echo "   make web-install   - Установить web зависимости"
    echo "   make web-dev       - Запустить dev сервер"
    echo "   make update        - Обновить все зависимости"
    echo "   make update-check  - Проверить устаревшие пакеты"
    echo "   make help          - Показать все команды"
else
    echo -e "${YELLOW}⚠️  Makefile не найден${NC}"
fi
echo ""

# 9. Итоговый статус
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}✅ СИНХРОНИЗАЦИЯ ЗАВЕРШЕНА${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📚 Следующие шаги:"
echo "   1. Настройте .env файлы (если нужно)"
echo "   2. Запустите: make web-dev"
echo "   3. Откройте: http://localhost:3000"
echo ""
echo "📖 Документация:"
echo "   - START_HERE.md       - Быстрый старт"
echo "   - DOCS_INDEX.md       - Навигация по документации"
echo "   - UPDATE_GUIDE.md     - Руководство по обновлению"
echo ""
echo "🆘 Помощь: make help"
echo ""

exit 0

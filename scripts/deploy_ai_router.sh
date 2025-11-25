#!/bin/bash

# Скрипт для развертывания AI Router в Supabase
# Использование: ./scripts/deploy_ai_router.sh

set -e

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Развертывание AI Router в Supabase${NC}"
echo "=========================================="
echo ""

# Проверка Supabase CLI
if ! command -v supabase &> /dev/null; then
    echo -e "${RED}❌ Supabase CLI не установлен${NC}"
    echo "Установите:"
    echo "  brew install supabase/tap/supabase"
    echo "  или"
    echo "  npm install -g supabase"
    exit 1
fi

echo -e "${GREEN}✅ Supabase CLI установлен${NC}"
echo ""

# Шаг 1: Создание таблиц
echo -e "${YELLOW}📋 Шаг 1: Создание таблиц в Supabase${NC}"
echo ""

# Проверка подключения к проекту
if ! supabase projects list &> /dev/null; then
    echo -e "${YELLOW}⚠️  Необходимо войти в Supabase${NC}"
    echo "Выполните: supabase login"
    echo ""
    read -p "Продолжить после входа? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Проверка связи с проектом
if [ ! -f ".supabase/config.toml" ]; then
    echo -e "${YELLOW}⚠️  Проект не связан с Supabase${NC}"
    echo "Выполните: supabase link --project-ref YOUR_PROJECT_REF"
    echo ""
    read -p "Введите project ref: " PROJECT_REF
    if [ -z "$PROJECT_REF" ]; then
        echo -e "${RED}❌ Project ref не указан${NC}"
        exit 1
    fi
    supabase link --project-ref "$PROJECT_REF"
fi

echo -e "${GREEN}✅ Проект связан${NC}"
echo ""

# Применение миграции
echo -e "${YELLOW}Применение миграции для создания таблиц...${NC}"
if supabase db push; then
    echo -e "${GREEN}✅ Таблицы созданы${NC}"
else
    echo -e "${YELLOW}⚠️  Миграция через CLI не удалась. Примените вручную:${NC}"
    echo "1. Откройте Supabase Dashboard → SQL Editor"
    echo "2. Скопируйте содержимое: supabase/migrations/001_create_ai_tables.sql"
    echo "3. Выполните запрос"
    echo ""
    read -p "Продолжить после создания таблиц? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo ""

# Шаг 2: Настройка секретов
echo -e "${YELLOW}🔐 Шаг 2: Настройка переменных окружения${NC}"
echo ""

# Проверка существующих секретов
echo "Проверка секретов..."
SECRETS=$(supabase secrets list 2>/dev/null || echo "")

if echo "$SECRETS" | grep -q "OPENAI_API_KEY"; then
    echo -e "${GREEN}✅ OPENAI_API_KEY установлен${NC}"
else
    echo -e "${YELLOW}⚠️  OPENAI_API_KEY не установлен${NC}"
    read -p "Введите OPENAI_API_KEY (или нажмите Enter чтобы пропустить): " OPENAI_KEY
    if [ ! -z "$OPENAI_KEY" ]; then
        supabase secrets set OPENAI_API_KEY="$OPENAI_KEY"
        echo -e "${GREEN}✅ OPENAI_API_KEY установлен${NC}"
    fi
fi

if echo "$SECRETS" | grep -q "DEEPSEEK_API_KEY"; then
    echo -e "${GREEN}✅ DEEPSEEK_API_KEY установлен${NC}"
else
    echo -e "${YELLOW}⚠️  DEEPSEEK_API_KEY не установлен${NC}"
    read -p "Введите DEEPSEEK_API_KEY (или нажмите Enter чтобы пропустить): " DEEPSEEK_KEY
    if [ ! -z "$DEEPSEEK_KEY" ]; then
        supabase secrets set DEEPSEEK_API_KEY="$DEEPSEEK_KEY"
        echo -e "${GREEN}✅ DEEPSEEK_API_KEY установлен${NC}"
    fi
fi

if echo "$SECRETS" | grep -q "ANTHROPIC_API_KEY"; then
    echo -e "${GREEN}✅ ANTHROPIC_API_KEY установлен${NC}"
else
    echo -e "${YELLOW}⚠️  ANTHROPIC_API_KEY не установлен${NC}"
    read -p "Введите ANTHROPIC_API_KEY (или нажмите Enter чтобы пропустить): " ANTHROPIC_KEY
    if [ ! -z "$ANTHROPIC_KEY" ]; then
        supabase secrets set ANTHROPIC_API_KEY="$ANTHROPIC_KEY"
        echo -e "${GREEN}✅ ANTHROPIC_API_KEY установлен${NC}"
    fi
fi

if echo "$SECRETS" | grep -q "OPENROUTER_API_KEY"; then
    echo -e "${GREEN}✅ OPENROUTER_API_KEY установлен${NC}"
else
    echo -e "${YELLOW}⚠️  OPENROUTER_API_KEY не установлен${NC}"
    read -p "Введите OPENROUTER_API_KEY (или нажмите Enter чтобы пропустить): " OPENROUTER_KEY
    if [ ! -z "$OPENROUTER_KEY" ]; then
        supabase secrets set OPENROUTER_API_KEY="$OPENROUTER_KEY"
        echo -e "${GREEN}✅ OPENROUTER_API_KEY установлен${NC}"
    fi
fi

# Получение SUPABASE_URL и SUPABASE_SERVICE_ROLE_KEY
PROJECT_REF=$(grep 'project_id' .supabase/config.toml 2>/dev/null | cut -d '"' -f 2 || echo "")
if [ ! -z "$PROJECT_REF" ]; then
    SUPABASE_URL="https://${PROJECT_REF}.supabase.co"
    echo ""
    echo -e "${YELLOW}⚠️  Установите SUPABASE_URL и SUPABASE_SERVICE_ROLE_KEY вручную:${NC}"
    echo "  supabase secrets set SUPABASE_URL=\"$SUPABASE_URL\""
    echo "  supabase secrets set SUPABASE_SERVICE_ROLE_KEY=\"YOUR_SERVICE_ROLE_KEY\""
    echo ""
    echo "Service Role Key можно найти в: Dashboard → Settings → API → service_role key"
    echo ""
    read -p "Продолжить? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo ""

# Шаг 3: Развертывание Edge Function
echo -e "${YELLOW}📦 Шаг 3: Развертывание Edge Function${NC}"
echo ""

if supabase functions deploy ai-router; then
    echo -e "${GREEN}✅ Edge Function развернута${NC}"
else
    echo -e "${RED}❌ Ошибка при развертывании${NC}"
    exit 1
fi

echo ""

# Шаг 4: Проверка развертывания
echo -e "${YELLOW}🔍 Шаг 4: Проверка развертывания${NC}"
echo ""

FUNCTIONS=$(supabase functions list)
if echo "$FUNCTIONS" | grep -q "ai-router"; then
    echo -e "${GREEN}✅ Функция ai-router найдена${NC}"
    echo "$FUNCTIONS" | grep "ai-router"
else
    echo -e "${RED}❌ Функция ai-router не найдена${NC}"
    exit 1
fi

echo ""
echo "=========================================="
echo -e "${GREEN}✅ Развертывание завершено!${NC}"
echo ""
echo "📊 Следующие шаги:"
echo "1. Протестируйте функцию: ./scripts/test_ai_router.sh"
echo "2. Проверьте метрики в Supabase Dashboard → SQL Editor:"
echo "   SELECT * FROM ai_usage_metrics ORDER BY created_at DESC LIMIT 10;"
echo "3. Интегрируйте в n8n workflows (см. docs/DEPLOYMENT_GUIDE.md)"
echo ""


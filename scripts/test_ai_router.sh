#!/bin/bash

# Скрипт для тестирования AI Router Edge Function
# Использование: ./scripts/test_ai_router.sh

set -e

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "🧪 Тестирование AI Router Edge Function"
echo "========================================"

# Проверка переменных окружения
if [ -z "$SUPABASE_URL" ]; then
    echo -e "${RED}❌ SUPABASE_URL не установлен${NC}"
    echo "Установите: export SUPABASE_URL=https://your-project.supabase.co"
    exit 1
fi

if [ -z "$SUPABASE_SERVICE_ROLE_KEY" ]; then
    echo -e "${RED}❌ SUPABASE_SERVICE_ROLE_KEY не установлен${NC}"
    echo "Установите: export SUPABASE_SERVICE_ROLE_KEY=your-key"
    exit 1
fi

FUNCTION_URL="${SUPABASE_URL}/functions/v1/ai-router"

echo ""
echo "📡 URL функции: $FUNCTION_URL"
echo ""

# Тест 1: Простая задача (должна использовать Ollama или DeepSeek)
echo -e "${YELLOW}Тест 1: Простая задача анализа${NC}"
RESPONSE1=$(curl -s -X POST "$FUNCTION_URL" \
  -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "simple_analysis",
    "prompt": "Analyze this: What is 2+2?",
    "use_cache": false,
    "temperature": 0.7,
    "max_tokens": 100
  }')

echo "Ответ:"
echo "$RESPONSE1" | jq '.' 2>/dev/null || echo "$RESPONSE1"

MODEL1=$(echo "$RESPONSE1" | jq -r '.model_used' 2>/dev/null || echo "unknown")
COST1=$(echo "$RESPONSE1" | jq -r '.cost' 2>/dev/null || echo "0")

if [ "$MODEL1" != "null" ] && [ "$MODEL1" != "unknown" ]; then
    echo -e "${GREEN}✅ Тест 1 пройден. Модель: $MODEL1, Стоимость: \$$COST1${NC}"
else
    echo -e "${RED}❌ Тест 1 не прошел${NC}"
fi

echo ""
sleep 2

# Тест 2: Генерация кода (должна использовать Ollama Codellama или DeepSeek Coder)
echo -e "${YELLOW}Тест 2: Генерация кода${NC}"
RESPONSE2=$(curl -s -X POST "$FUNCTION_URL" \
  -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "code_generation",
    "prompt": "Write a function to calculate factorial in JavaScript",
    "use_cache": false,
    "temperature": 0.2,
    "max_tokens": 200
  }')

echo "Ответ:"
echo "$RESPONSE2" | jq '.' 2>/dev/null || echo "$RESPONSE2"

MODEL2=$(echo "$RESPONSE2" | jq -r '.model_used' 2>/dev/null || echo "unknown")
COST2=$(echo "$RESPONSE2" | jq -r '.cost' 2>/dev/null || echo "0")

if [ "$MODEL2" != "null" ] && [ "$MODEL2" != "unknown" ]; then
    echo -e "${GREEN}✅ Тест 2 пройден. Модель: $MODEL2, Стоимость: \$$COST2${NC}"
else
    echo -e "${RED}❌ Тест 2 не прошел${NC}"
fi

echo ""
sleep 2

# Тест 3: Кэширование (второй запрос должен быть из кэша)
echo -e "${YELLOW}Тест 3: Кэширование${NC}"
RESPONSE3=$(curl -s -X POST "$FUNCTION_URL" \
  -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "simple_analysis",
    "prompt": "Analyze this: What is 2+2?",
    "use_cache": true,
    "temperature": 0.7,
    "max_tokens": 100
  }')

CACHED=$(echo "$RESPONSE3" | jq -r '.cached' 2>/dev/null || echo "false")

if [ "$CACHED" = "true" ]; then
    echo -e "${GREEN}✅ Тест 3 пройден. Ответ из кэша!${NC}"
else
    echo -e "${YELLOW}⚠️  Тест 3: Кэш не сработал (возможно первый запрос)${NC}"
fi

echo ""
sleep 2

# Тест 4: Оптимизация кода (должна использовать Ollama Codellama или DeepSeek Coder)
echo -e "${YELLOW}Тест 4: Оптимизация кода${NC}"
RESPONSE4=$(curl -s -X POST "$FUNCTION_URL" \
  -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "code_optimization",
    "prompt": "Optimize this code: function sum(a, b) { return a + b; }",
    "use_cache": false,
    "temperature": 0.2,
    "max_tokens": 300
  }')

echo "Ответ:"
echo "$RESPONSE4" | jq '.' 2>/dev/null || echo "$RESPONSE4"

MODEL4=$(echo "$RESPONSE4" | jq -r '.model_used' 2>/dev/null || echo "unknown")
COST4=$(echo "$RESPONSE4" | jq -r '.cost' 2>/dev/null || echo "0")

if [ "$MODEL4" != "null" ] && [ "$MODEL4" != "unknown" ]; then
    echo -e "${GREEN}✅ Тест 4 пройден. Модель: $MODEL4, Стоимость: \$$COST4${NC}"
    
    # Проверка что используется дешевая модель
    if [[ "$MODEL4" == *"codellama"* ]] || [[ "$MODEL4" == *"deepseek"* ]]; then
        echo -e "${GREEN}   ✅ Используется оптимизированная модель (Ollama/DeepSeek)${NC}"
    fi
else
    echo -e "${RED}❌ Тест 4 не прошел${NC}"
fi

echo ""
echo "========================================"
echo "📊 Сводка тестов:"
echo ""
echo "Тест 1 (Простой анализ): Модель=$MODEL1, Стоимость=\$$COST1"
echo "Тест 2 (Генерация кода): Модель=$MODEL2, Стоимость=\$$COST2"
echo "Тест 3 (Кэширование): Cached=$CACHED"
echo "Тест 4 (Оптимизация): Модель=$MODEL4, Стоимость=\$$COST4"
echo ""

# Проверка метрик в Supabase
echo "📈 Проверка метрик в Supabase..."
echo "Выполните в Supabase SQL Editor:"
echo ""
echo "SELECT * FROM ai_usage_metrics ORDER BY created_at DESC LIMIT 5;"
echo "SELECT * FROM ai_usage_daily_summary WHERE date = CURRENT_DATE;"
echo ""

echo -e "${GREEN}✅ Тестирование завершено!${NC}"


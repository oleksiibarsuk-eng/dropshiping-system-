#!/usr/bin/env bash

# Скрипт для связывания Supabase проекта
# Использование: ./scripts/link_supabase.sh [PROJECT_REF]

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

echo "🔗 Связывание Supabase проекта"
echo "================================"
echo ""

# Проверка установки Supabase CLI
if ! command -v supabase &> /dev/null; then
  echo "❌ Supabase CLI не установлен"
  echo "Установите: brew install supabase/tap/supabase"
  exit 1
fi

# Проверка логина
echo "🔍 Проверка авторизации..."
if ! supabase projects list &> /dev/null; then
  echo "⚠️  Необходимо войти в Supabase CLI"
  echo ""
  echo "Выполните в терминале:"
  echo "  supabase login"
  echo ""
  echo "Это откроет браузер для авторизации."
  echo "После авторизации запустите этот скрипт снова."
  exit 1
fi

echo "✅ Авторизация в Supabase CLI выполнена"
echo ""

# Получение PROJECT_REF
if [ -n "$1" ]; then
  PROJECT_REF="$1"
else
  echo "📋 Список ваших проектов:"
  echo ""
  supabase projects list
  echo ""
  echo "Где найти PROJECT_REF:"
  echo "  1. В URL проекта: https://app.supabase.com/project/YOUR_PROJECT_REF"
  echo "  2. В Dashboard: Settings → General → Reference ID"
  echo ""
  read -p "Введите PROJECT_REF: " PROJECT_REF
fi

if [ -z "$PROJECT_REF" ]; then
  echo "❌ PROJECT_REF не указан"
  exit 1
fi

# Связывание проекта
echo ""
echo "🔗 Связывание проекта: $PROJECT_REF"
if supabase link --project-ref "$PROJECT_REF"; then
  echo ""
  echo "✅ Проект успешно связан!"
  echo ""
  echo "Следующие шаги:"
  echo "  1. Настройте секреты: supabase secrets set KEY=value"
  echo "  2. Запустите деплой: make deploy-agents"
else
  echo ""
  echo "❌ Ошибка при связывании проекта"
  exit 1
fi


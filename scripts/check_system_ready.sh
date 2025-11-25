#!/usr/bin/env bash
set -euo pipefail

# Скрипт проверки готовности системы
# Проверяет наличие всех необходимых компонентов для работы проекта
# Использование: ./scripts/check_system_ready.sh

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Счетчики
TOTAL_CHECKS=0
PASSED_CHECKS=0
FAILED_CHECKS=0
WARNING_CHECKS=0

# Функции для вывода
heading() {
  echo
  echo -e "${BLUE}========================================${NC}"
  echo -e "${BLUE}$1${NC}"
  echo -e "${BLUE}========================================${NC}"
  echo
}

check_item() {
  local name="$1"
  local status="$2"
  local message="$3"
  
  TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
  
  case "$status" in
    "pass")
      echo -e "${GREEN}✅${NC} $name: $message"
      PASSED_CHECKS=$((PASSED_CHECKS + 1))
      ;;
    "fail")
      echo -e "${RED}❌${NC} $name: $message"
      FAILED_CHECKS=$((FAILED_CHECKS + 1))
      ;;
    "warn")
      echo -e "${YELLOW}⚠️ ${NC} $name: $message"
      WARNING_CHECKS=$((WARNING_CHECKS + 1))
      ;;
  esac
}

check_cmd() {
  command -v "$1" >/dev/null 2>&1
}

# Проверка инструментов
check_tools() {
  heading "Проверка инструментов"
  
  local tools=(
    "git:Git"
    "node:Node.js"
    "python3:Python 3"
    "bw:Bitwarden CLI"
    "jq:jq"
    "supabase:Supabase CLI"
    "docker:Docker"
    "pnpm:pnpm"
  )
  
  for tool_info in "${tools[@]}"; do
    IFS=':' read -r cmd name <<< "$tool_info"
    if check_cmd "$cmd"; then
      local version=""
      case "$cmd" in
        "git") version=$(git --version 2>/dev/null | head -1) ;;
        "node") version=$(node --version 2>/dev/null) ;;
        "python3") version=$(python3 --version 2>/dev/null) ;;
        "bw") version=$(bw --version 2>/dev/null | head -1) ;;
        "jq") version=$(jq --version 2>/dev/null) ;;
        "supabase") version=$(supabase --version 2>/dev/null | head -1) ;;
        "docker") version=$(docker --version 2>/dev/null) ;;
        "pnpm") version=$(pnpm --version 2>/dev/null) ;;
      esac
      check_item "$name" "pass" "установлен ${version:-}"
    else
      check_item "$name" "fail" "не установлен"
    fi
  done
}

# Проверка структуры проекта
check_project_structure() {
  heading "Проверка структуры проекта"
  
  local required_dirs=(
    "docs:Документация"
    "scripts:Скрипты"
    "n8n-workflows:n8n workflows"
    "supabase/migrations:Миграции Supabase"
    "supabase/functions:Edge Functions"
    "config:Конфигурация"
  )
  
  for dir_info in "${required_dirs[@]}"; do
    IFS=':' read -r dir name <<< "$dir_info"
    if [ -d "$dir" ]; then
      check_item "$name" "pass" "директория существует"
    else
      check_item "$name" "fail" "директория отсутствует"
    fi
  done
  
  # Проверка важных файлов
  local important_files=(
    "README.md:README"
    "package.json:package.json"
    "requirements.txt:requirements.txt"
    ".gitignore:.gitignore"
    "Makefile:Makefile"
  )
  
  for file_info in "${important_files[@]}"; do
    IFS=':' read -r file name <<< "$file_info"
    if [ -f "$file" ]; then
      check_item "$name" "pass" "файл существует"
    else
      check_item "$name" "warn" "файл отсутствует"
    fi
  done
}

# Проверка зависимостей
check_dependencies() {
  heading "Проверка зависимостей"
  
  # Node.js зависимости
  if [ -f "package.json" ]; then
    if [ -d "node_modules" ]; then
      check_item "Node.js зависимости" "pass" "установлены"
    else
      check_item "Node.js зависимости" "fail" "не установлены (выполните: pnpm install)"
    fi
  else
    check_item "Node.js зависимости" "warn" "package.json не найден"
  fi
  
  # Python зависимости
  if [ -f "requirements.txt" ]; then
    if python3 -c "import openai" 2>/dev/null; then
      check_item "Python зависимости" "pass" "основные пакеты установлены"
    else
      check_item "Python зависимости" "warn" "некоторые пакеты могут отсутствовать"
    fi
  else
    check_item "Python зависимости" "warn" "requirements.txt не найден"
  fi
}

# Проверка Bitwarden
check_bitwarden() {
  heading "Проверка Bitwarden"
  
  if ! check_cmd "bw"; then
    check_item "Bitwarden CLI" "fail" "не установлен"
    return
  fi
  
  check_item "Bitwarden CLI" "pass" "установлен"
  
  if [ -z "${BW_SESSION:-}" ]; then
    check_item "Bitwarden сессия" "fail" "не установлена (выполните: export BW_SESSION=\$(bw unlock --raw))"
  else
    if bw status &>/dev/null; then
      check_item "Bitwarden сессия" "pass" "активна"
    else
      check_item "Bitwarden сессия" "fail" "недействительна"
    fi
  fi
  
  # Проверка .env файла
  if [ -f ".env" ]; then
    check_item ".env файл" "pass" "существует"
  else
    check_item ".env файл" "warn" "отсутствует (может быть синхронизирован из Bitwarden)"
  fi
}

# Проверка Supabase
check_supabase() {
  heading "Проверка Supabase"
  
  if ! check_cmd "supabase"; then
    check_item "Supabase CLI" "fail" "не установлен"
    return
  fi
  
  check_item "Supabase CLI" "pass" "установлен"
  
  # Проверка логина
  if supabase projects list &>/dev/null 2>&1; then
    check_item "Supabase логин" "pass" "выполнен"
    
    # Проверка связи с проектом
    if [ -f ".supabase/config.toml" ]; then
      check_item "Supabase проект" "pass" "связан"
      
      # Проверка миграций
      if [ -d "supabase/migrations" ] && [ "$(ls -A supabase/migrations/*.sql 2>/dev/null | wc -l)" -gt 0 ]; then
        check_item "Supabase миграции" "pass" "найдены"
      else
        check_item "Supabase миграции" "warn" "не найдены"
      fi
      
      # Проверка Edge Functions
      if [ -d "supabase/functions" ] && [ "$(ls -A supabase/functions 2>/dev/null | wc -l)" -gt 0 ]; then
        check_item "Edge Functions" "pass" "найдены"
      else
        check_item "Edge Functions" "warn" "не найдены"
      fi
    else
      check_item "Supabase проект" "fail" "не связан (выполните: supabase link --project-ref YOUR_PROJECT_REF)"
    fi
  else
    check_item "Supabase логин" "fail" "не выполнен (выполните: supabase login)"
  fi
}

# Проверка API ключей в Bitwarden (без отображения значений)
check_api_keys() {
  heading "Проверка API ключей в Bitwarden"
  
  if [ -z "${BW_SESSION:-}" ]; then
    check_item "API ключи" "warn" "нельзя проверить (Bitwarden не разблокирован)"
    return
  fi
  
  if ! bw status &>/dev/null; then
    check_item "API ключи" "warn" "нельзя проверить (Bitwarden сессия недействительна)"
    return
  fi
  
  local api_keys=(
    "OpenAI API:OPENAI_API_KEY"
    "Claude API:ANTHROPIC_API_KEY"
    "DeepSeek API:DEEPSEEK_API_KEY"
    "OpenRouter API:OPENROUTER_API_KEY"
    "Supabase Main:SUPABASE_URL"
    "eBay PROD:EBAY_APP_ID"
    "Shopify Main Store:SHOPIFY_API_KEY"
  )
  
  local found_count=0
  local total_count=${#api_keys[@]}
  
  for key_info in "${api_keys[@]}"; do
    IFS=':' read -r item_name key_name <<< "$key_info"
    if bw get item "$item_name" &>/dev/null; then
      found_count=$((found_count + 1))
    fi
  done
  
  if [ $found_count -eq $total_count ]; then
    check_item "API ключи в Bitwarden" "pass" "все найдены ($found_count/$total_count)"
  elif [ $found_count -gt 0 ]; then
    check_item "API ключи в Bitwarden" "warn" "найдено $found_count из $total_count"
  else
    check_item "API ключи в Bitwarden" "fail" "не найдены"
  fi
}

# Проверка n8n workflows
check_n8n_workflows() {
  heading "Проверка n8n workflows"
  
  if [ -d "n8n-workflows" ]; then
    local workflow_count=$(find n8n-workflows -name "*.json" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$workflow_count" -gt 0 ]; then
      check_item "n8n workflows" "pass" "найдено $workflow_count workflow(s)"
    else
      check_item "n8n workflows" "warn" "директория пуста"
    fi
  else
    check_item "n8n workflows" "warn" "директория не найдена"
  fi
}

# Проверка платформ (наличие документации и настройка)
check_platforms_docs() {
  heading "Проверка документации по платформам"
  
  local platform_docs=(
    "docs/SETUP_SHOPIFY.md:Shopify"
    "docs/SETUP_EBAY.md:eBay"
    "docs/SETUP_META.md:Meta Business"
    "docs/SETUP_AUTODS.md:AutoDS"
    "docs/SETUP_N8N.md:n8n"
    "docs/SETUP_OPENAI.md:OpenAI"
    "docs/SETUP_TELEGRAM.md:Telegram"
    "docs/SETUP_SUPABASE.md:Supabase"
  )
  
  for doc_info in "${platform_docs[@]}"; do
    IFS=':' read -r doc_file platform_name <<< "$doc_info"
    if [ -f "$doc_file" ]; then
      check_item "$platform_name документация" "pass" "существует"
    else
      check_item "$platform_name документация" "warn" "отсутствует"
    fi
  done
}

# Проверка настроенных платформ (через Bitwarden)
check_platforms() {
  heading "Проверка настроенных платформ"
  
  if [ -z "${BW_SESSION:-}" ] || ! bw status &>/dev/null; then
    check_item "Платформы" "warn" "нельзя проверить (Bitwarden не разблокирован)"
    return
  fi
  
  # Shopify
  if bw get item "Shopify Main Store" &>/dev/null 2>&1; then
    check_item "Shopify" "pass" "настроен (ключи в Bitwarden)"
  else
    check_item "Shopify" "fail" "не настроен"
  fi
  
  # eBay
  if bw get item "eBay PROD" &>/dev/null 2>&1; then
    check_item "eBay" "pass" "настроен (ключи в Bitwarden)"
  else
    check_item "eBay" "fail" "не настроен"
  fi
  
  # Meta/Facebook
  if bw get item "Meta Business API" &>/dev/null 2>&1 || bw get item "Facebook API" &>/dev/null 2>&1; then
    check_item "Meta Business" "pass" "настроен (ключи в Bitwarden)"
  else
    check_item "Meta Business" "fail" "не настроен"
  fi
  
  # AutoDS
  if bw get item "AutoDS API" &>/dev/null 2>&1; then
    check_item "AutoDS" "pass" "настроен (ключи в Bitwarden)"
  else
    check_item "AutoDS" "fail" "не настроен"
  fi
  
  # Telegram
  if bw get item "Telegram Bot" &>/dev/null 2>&1; then
    check_item "Telegram" "pass" "настроен (ключи в Bitwarden)"
  else
    check_item "Telegram" "fail" "не настроен"
  fi
}

# Проверка развернутых Edge Functions в Supabase
check_supabase_functions() {
  heading "Проверка Edge Functions в Supabase"
  
  if ! check_cmd "supabase"; then
    check_item "Edge Functions" "warn" "Supabase CLI не установлен"
    return
  fi
  
  if ! supabase projects list &>/dev/null 2>&1; then
    check_item "Edge Functions" "warn" "Supabase не авторизован"
    return
  fi
  
  # Проверка локальных функций
  if [ -d "supabase/functions" ]; then
    local function_count=$(find supabase/functions -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')
    if [ "$function_count" -gt 0 ]; then
      check_item "Локальные Edge Functions" "pass" "найдено $function_count функция(й)"
      
      # Проверка конкретных функций
      if [ -d "supabase/functions/ai-router" ]; then
        check_item "AI Router функция" "pass" "найдена локально"
      else
        check_item "AI Router функция" "warn" "не найдена локально"
      fi
    else
      check_item "Локальные Edge Functions" "warn" "не найдены"
    fi
  else
    check_item "Локальные Edge Functions" "warn" "директория не найдена"
  fi
  
  # Попытка проверить развернутые функции (требует связи с проектом)
  if [ -f ".supabase/config.toml" ]; then
    # Проверка через Supabase CLI (если возможно)
    if supabase functions list &>/dev/null 2>&1; then
      local deployed_count=$(supabase functions list 2>/dev/null | grep -c "ai-router" || echo "0")
      if [ "$deployed_count" -gt 0 ]; then
        check_item "Развернутые Edge Functions" "pass" "AI Router развернут"
      else
        check_item "Развернутые Edge Functions" "warn" "AI Router не развернут"
      fi
    else
      check_item "Развернутые Edge Functions" "warn" "не удалось проверить (требуется связь с проектом)"
    fi
  else
    check_item "Развернутые Edge Functions" "warn" "проект не связан"
  fi
}

# Проверка состояния базы данных Supabase
check_supabase_database() {
  heading "Проверка базы данных Supabase"
  
  if ! check_cmd "supabase"; then
    check_item "База данных" "warn" "Supabase CLI не установлен"
    return
  fi
  
  if ! supabase projects list &>/dev/null 2>&1; then
    check_item "База данных" "warn" "Supabase не авторизован"
    return
  fi
  
  if [ ! -f ".supabase/config.toml" ]; then
    check_item "База данных" "warn" "проект не связан"
    return
  fi
  
  # Проверка миграций
  if [ -d "supabase/migrations" ]; then
    local migration_count=$(find supabase/migrations -name "*.sql" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$migration_count" -gt 0 ]; then
      check_item "Миграции базы данных" "pass" "найдено $migration_count миграция(й)"
      
      # Проверка конкретных таблиц (если есть миграция для AI)
      if grep -q "ai_cache\|ai_usage_metrics" supabase/migrations/*.sql 2>/dev/null; then
        check_item "AI таблицы" "pass" "миграции найдены"
      else
        check_item "AI таблицы" "warn" "миграции не найдены"
      fi
    else
      check_item "Миграции базы данных" "warn" "не найдены"
    fi
  else
    check_item "Миграции базы данных" "warn" "директория не найдена"
  fi
}

# Проверка браузерных инструментов
check_browser_tools() {
  heading "Проверка браузерных инструментов"
  
  # Проверка Chrome
  if [ -d "/Applications/Google Chrome.app" ] || command -v google-chrome >/dev/null 2>&1 || command -v chromium >/dev/null 2>&1; then
    check_item "Chrome/Chromium" "pass" "установлен"
  else
    check_item "Chrome/Chromium" "warn" "не найден (требуется для автоматизации платформ)"
  fi
  
  # Проверка Puppeteer
  if [ -f "package.json" ] && grep -q "puppeteer" package.json 2>/dev/null; then
    check_item "Puppeteer" "pass" "в зависимостях"
  elif [ -d "node_modules" ] && [ -d "node_modules/puppeteer" ]; then
    check_item "Puppeteer" "pass" "установлен"
  else
    check_item "Puppeteer" "warn" "не установлен (опционально для автоматизации)"
  fi
  
  # Проверка Selenium
  if [ -f "requirements.txt" ] && grep -q "selenium" requirements.txt 2>/dev/null; then
    check_item "Selenium" "pass" "в зависимостях"
  elif python3 -c "import selenium" 2>/dev/null; then
    check_item "Selenium" "pass" "установлен"
  else
    check_item "Selenium" "warn" "не установлен (опционально для автоматизации)"
  fi
  
  # Проверка MCP browser extension
  if [ -f "$HOME/.cursor/mcp.json" ]; then
    if grep -q "browser-tools-mcp\|browser-extension" "$HOME/.cursor/mcp.json" 2>/dev/null; then
      check_item "MCP Browser Extension" "pass" "настроен"
    else
      check_item "MCP Browser Extension" "warn" "не настроен (см. docs/SETUP_MCP_BROWSER.md)"
    fi
  else
    check_item "MCP Browser Extension" "warn" "конфигурация не найдена (см. docs/SETUP_MCP_BROWSER.md)"
  fi
}

# Итоговый отчет
generate_summary() {
  heading "Итоговый отчет"
  
  echo "Всего проверок: $TOTAL_CHECKS"
  echo -e "${GREEN}Успешно: $PASSED_CHECKS${NC}"
  echo -e "${YELLOW}Предупреждений: $WARNING_CHECKS${NC}"
  echo -e "${RED}Ошибок: $FAILED_CHECKS${NC}"
  echo
  
  local success_rate=$((PASSED_CHECKS * 100 / TOTAL_CHECKS))
  
  if [ $FAILED_CHECKS -eq 0 ] && [ $WARNING_CHECKS -eq 0 ]; then
    echo -e "${GREEN}✅ Система полностью готова!${NC}"
    echo
    return 0
  elif [ $FAILED_CHECKS -eq 0 ]; then
    echo -e "${YELLOW}⚠️  Система в основном готова, но есть предупреждения${NC}"
    echo
    return 0
  else
    echo -e "${RED}❌ Система не готова. Необходимо исправить ошибки${NC}"
    echo
    echo "Рекомендации:"
    echo "  1. Запустите: ./scripts/setup_project.sh"
    echo "  2. Следуйте инструкциям в docs/PHASE_0_CHECKLIST.md"
    echo "  3. Используйте интерактивный мастер: ./scripts/setup_wizard.sh"
    echo
    return 1
  fi
}

# Главная функция
main() {
  echo -e "${BLUE}🔍 Проверка готовности системы${NC}"
  echo "=========================================="
  
  # Парсинг аргументов
  local platforms_only=false
  for arg in "$@"; do
    case $arg in
      --platforms-only)
        platforms_only=true
        shift
        ;;
      *)
        ;;
    esac
  done
  
  if [ "$platforms_only" = true ]; then
    check_platforms
    check_platforms_docs
    generate_summary
    return
  fi
  
  check_tools
  check_project_structure
  check_dependencies
  check_bitwarden
  check_supabase
  check_supabase_functions
  check_supabase_database
  check_api_keys
  check_n8n_workflows
  check_platforms_docs
  check_platforms
  check_browser_tools
  
  generate_summary
}

# Запуск
main "$@"


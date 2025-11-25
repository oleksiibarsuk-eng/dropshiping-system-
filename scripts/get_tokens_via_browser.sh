#!/usr/bin/env bash

# Скрипт для получения токенов через браузер с помощью MCP Browser Tools
# Использование: ./scripts/get_tokens_via_browser.sh [service_name]
# Доступные сервисы: supabase, vercel, notion, figma

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Цвета
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_header() {
  echo ""
  echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo -e "${BLUE}  $1${NC}"
  echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo ""
}

print_success() {
  echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
  echo -e "${RED}❌ $1${NC}"
}

print_warning() {
  echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
  echo -e "${BLUE}ℹ️  $1${NC}"
}

# Проверка, что Cursor Browser MCP установлен
check_browser_mcp() {
  if ! grep -q "cursor-browser-extension" "$HOME/.cursor/mcp.json" 2>/dev/null; then
    print_warning "Browser MCP не установлен в Cursor"
    echo ""
    echo "Добавьте в ~/.cursor/mcp.json:"
    cat <<'EOF'
{
  "mcpServers": {
    "cursor-browser-extension": {
      "command": "npx",
      "args": ["-y", "@agentdeskai/browser-tools-mcp@1.2.0"]
    }
  }
}
EOF
    echo ""
    read -p "Установить автоматически? (y/n): " install
    if [ "$install" = "y" ]; then
      install_browser_mcp
    else
      exit 1
    fi
  fi
  print_success "Browser MCP установлен"
}

install_browser_mcp() {
  CURSOR_MCP_CONFIG="$HOME/.cursor/mcp.json"

  if [ ! -f "$CURSOR_MCP_CONFIG" ]; then
    echo '{"mcpServers":{}}' > "$CURSOR_MCP_CONFIG"
  fi

  # Создаем резервную копию
  cp "$CURSOR_MCP_CONFIG" "$CURSOR_MCP_CONFIG.backup.$(date +%Y%m%d_%H%M%S)"

  # Добавляем Browser MCP
  jq '.mcpServers["cursor-browser-extension"] = {
    "command": "npx",
    "args": ["-y", "@agentdeskai/browser-tools-mcp@1.2.0"]
  }' "$CURSOR_MCP_CONFIG" > "$CURSOR_MCP_CONFIG.tmp"

  mv "$CURSOR_MCP_CONFIG.tmp" "$CURSOR_MCP_CONFIG"

  print_success "Browser MCP установлен"
  print_warning "Перезапустите Cursor для применения изменений"
}

# Инструкции для ручного получения токенов
manual_instructions() {
  local service="$1"

  print_header "Получение токена для $service"

  case "$service" in
    supabase)
      echo "1. Откройте Safari (или ваш браузер)"
      echo "2. Перейдите на:"
      echo "   https://supabase.com/dashboard/project/bxxxzrazctnkgymywmsq/auth/advanced?showConnect=true&connectTab=mcp"
      echo ""
      echo "3. Если не авторизованы:"
      echo "   - Войдите в аккаунт Supabase"
      echo "   - Email: (ваш email)"
      echo ""
      echo "4. На странице MCP:"
      echo "   - Нажмите кнопку 'Generate Token' или 'Connect'"
      echo "   - Скопируйте сгенерированный токен"
      echo ""
      echo "5. Сохраните токен в Bitwarden:"
      echo "   ./scripts/setup_mcp_services.sh supabase"
      ;;

    vercel)
      echo "1. Откройте Safari"
      echo "2. Перейдите на:"
      echo "   https://vercel.com/account/tokens"
      echo ""
      echo "3. Если не авторизованы, войдите в аккаунт Vercel"
      echo ""
      echo "4. Создайте новый токен:"
      echo "   - Нажмите 'Create Token'"
      echo "   - Имя: 'Cursor MCP'"
      echo "   - Scope: Full Account (или выберите нужные проекты)"
      echo "   - Expiration: No Expiration (или выберите срок)"
      echo ""
      echo "5. Скопируйте токен (он показывается только один раз!)"
      echo ""
      echo "6. Сохраните токен в Bitwarden:"
      echo "   ./scripts/setup_mcp_services.sh vercel"
      ;;

    notion)
      echo "1. Откройте Safari"
      echo "2. Перейдите на:"
      echo "   https://www.notion.so/my-integrations"
      echo ""
      echo "3. Если не авторизованы, войдите в Notion"
      echo ""
      echo "4. Создайте интеграцию:"
      echo "   - Нажмите '+ New integration'"
      echo "   - Имя: 'Cursor MCP'"
      echo "   - Associated workspace: выберите ваш workspace"
      echo "   - Type: Internal"
      echo ""
      echo "5. Скопируйте 'Internal Integration Token'"
      echo ""
      echo "6. ВАЖНО: Дайте интеграции доступ к нужным страницам:"
      echo "   - Откройте страницу в Notion"
      echo "   - Нажмите '...' → Connections"
      echo "   - Найдите 'Cursor MCP' и добавьте"
      echo ""
      echo "7. Сохраните токен в Bitwarden:"
      echo "   ./scripts/setup_mcp_services.sh notion"
      ;;

    figma)
      echo "1. Откройте Safari"
      echo "2. Перейдите на:"
      echo "   https://www.figma.com/settings"
      echo ""
      echo "3. Если не авторизованы, войдите в Figma"
      echo ""
      echo "4. Прокрутите до секции 'Personal access tokens'"
      echo ""
      echo "5. Создайте новый токен:"
      echo "   - Нажмите 'Generate new token'"
      echo "   - Имя: 'Cursor MCP'"
      echo "   - Скопируйте токен (он показывается только один раз!)"
      echo ""
      echo "6. Сохраните токен в Bitwarden:"
      echo "   ./scripts/setup_mcp_services.sh figma"
      ;;

    huggingface)
      echo "1. Откройте Safari"
      echo "2. Перейдите на:"
      echo "   https://huggingface.co/settings/tokens"
      echo ""
      echo "3. Если не авторизованы, войдите в Hugging Face"
      echo ""
      echo "4. Создайте новый токен:"
      echo "   - Нажмите 'New token'"
      echo "   - Имя: 'Cursor MCP'"
      echo "   - Role: выберите 'Read' или 'Write'"
      echo ""
      echo "5. Скопируйте токен"
      echo ""
      echo "6. Сохраните токен в Bitwarden:"
      echo "   ./scripts/setup_mcp_services.sh huggingface"
      ;;

    browserbase)
      echo "1. Откройте Safari"
      echo "2. Перейдите на:"
      echo "   https://www.browserbase.com/settings/api"
      echo ""
      echo "3. Если не авторизованы, войдите в Browserbase"
      echo ""
      echo "4. Скопируйте 'API Key' (или создайте новый)"
      echo ""
      echo "5. Сохраните токен в Bitwarden:"
      echo "   ./scripts/setup_mcp_services.sh browserbase"
      ;;

    *)
      print_error "Неизвестный сервис: $service"
      exit 1
      ;;
  esac

  echo ""
  print_info "После получения токена запустите соответствующий скрипт настройки"
}

# Автоматическое открытие страницы в Safari
open_in_safari() {
  local service="$1"
  local url=""

  case "$service" in
    supabase)
      url="https://supabase.com/dashboard/project/bxxxzrazctnkgymywmsq/auth/advanced?showConnect=true&connectTab=mcp"
      ;;
    vercel)
      url="https://vercel.com/account/tokens"
      ;;
    notion)
      url="https://www.notion.so/my-integrations"
      ;;
    figma)
      url="https://www.figma.com/settings"
      ;;
    huggingface)
      url="https://huggingface.co/settings/tokens"
      ;;
    browserbase)
      url="https://www.browserbase.com/settings/api"
      ;;
    *)
      print_error "Неизвестный сервис: $service"
      return 1
      ;;
  esac

  if [ -n "$url" ]; then
    print_info "Открываю $url в Safari..."
    open -a Safari "$url"
    sleep 2
  fi
}

# Главная функция
main() {
  local service="${1:-menu}"

  print_header "Получение токенов через браузер"

  check_browser_mcp

  if [ "$service" = "menu" ]; then
    echo "Выберите сервис:"
    echo "  1) Supabase"
    echo "  2) Vercel"
    echo "  3) Notion"
    echo "  4) Figma"
    echo "  5) Hugging Face"
    echo "  6) Browserbase"
    echo "  0) Выход"
    echo ""
    read -p "Ваш выбор: " choice

    case "$choice" in
      1) service="supabase" ;;
      2) service="vercel" ;;
      3) service="notion" ;;
      4) service="figma" ;;
      5) service="huggingface" ;;
      6) service="browserbase" ;;
      0) exit 0 ;;
      *) print_error "Неверный выбор" ; exit 1 ;;
    esac
  fi

  echo ""
  print_info "Получение токена для: $service"
  echo ""

  read -p "Открыть страницу в Safari автоматически? (y/n): " open_browser

  if [ "$open_browser" = "y" ]; then
    open_in_safari "$service"
  fi

  manual_instructions "$service"

  echo ""
  read -p "У вас есть токен? Запустить скрипт настройки? (y/n): " run_setup

  if [ "$run_setup" = "y" ]; then
    "$PROJECT_ROOT/scripts/setup_mcp_services.sh" "$service"
  else
    echo ""
    print_info "Когда получите токен, запустите:"
    echo "  ./scripts/setup_mcp_services.sh $service"
  fi
}

main "$@"

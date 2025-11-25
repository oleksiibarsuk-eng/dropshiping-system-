#!/usr/bin/env bash

# Универсальный скрипт для настройки различных MCP сервисов в Cursor
# Использование: ./scripts/setup_mcp_services.sh [service_name]
# Доступные сервисы: supabase, vercel, browserbase, huggingface, all

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CURSOR_MCP_CONFIG="$HOME/.cursor/mcp.json"

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

# Проверка зависимостей
check_dependencies() {
  print_header "Проверка зависимостей"

  if ! command -v bw &> /dev/null; then
    print_error "Bitwarden CLI не установлен"
    echo "Установите: brew install bitwarden-cli"
    exit 1
  fi
  print_success "Bitwarden CLI установлен"

  if ! command -v jq &> /dev/null; then
    print_error "jq не установлен"
    echo "Установите: brew install jq"
    exit 1
  fi
  print_success "jq установлен"
}

# Проверка статуса Bitwarden
check_bitwarden_status() {
  BW_STATUS=$(bw status | jq -r '.status')

  if [ "$BW_STATUS" = "unauthenticated" ]; then
    print_error "Необходимо войти в Bitwarden CLI"
    echo ""
    echo "Выполните: bw login"
    exit 1
  fi

  if [ "$BW_STATUS" = "locked" ]; then
    if [ -z "$BW_SESSION" ]; then
      print_warning "Bitwarden заблокирован. Разблокируем..."
      echo ""
      BW_SESSION=$(bw unlock --raw)
      export BW_SESSION
      print_success "Bitwarden разблокирован"
    fi
  else
    print_success "Bitwarden уже разблокирован"
  fi
}

# Сохранение токена в Bitwarden
save_token_to_bitwarden() {
  local service_name="$1"
  local token="$2"
  local dashboard_url="$3"
  local notes="$4"

  ITEM_ID=$(bw list items --search "$service_name MCP Token" 2>/dev/null | jq -r '.[0].id // empty')

  if [ -n "$ITEM_ID" ]; then
    print_warning "Запись '$service_name MCP Token' уже существует"
    read -p "Обновить существующий токен? (y/n): " UPDATE_TOKEN

    if [ "$UPDATE_TOKEN" != "y" ]; then
      echo "Пропускаем обновление токена для $service_name"
      return 0
    fi

    ITEM=$(bw get item "$ITEM_ID")
    UPDATED_ITEM=$(echo "$ITEM" | jq --arg token "$token" '.login.password = $token')
    echo "$UPDATED_ITEM" | bw encode | bw edit item "$ITEM_ID" > /dev/null
    print_success "Токен обновлен в Bitwarden"
  else
    BW_ITEM=$(cat <<EOF
{
  "organizationId": null,
  "folderId": null,
  "type": 1,
  "name": "$service_name MCP Token",
  "notes": "$notes\nДата создания: $(date '+%Y-%m-%d %H:%M:%S')",
  "favorite": false,
  "login": {
    "username": "dropshipping-system",
    "password": "$token",
    "totp": null,
    "uris": [
      {
        "match": null,
        "uri": "$dashboard_url"
      }
    ]
  }
}
EOF
)

    echo "$BW_ITEM" | bw encode | bw create item > /dev/null
    print_success "Токен сохранен в Bitwarden"
  fi

  bw sync > /dev/null
}

# Обновление конфигурации MCP
update_mcp_config() {
  local service_name="$1"
  local url="$2"
  local auth_header_name="$3"
  local token="$4"

  # Создаем резервную копию
  cp "$CURSOR_MCP_CONFIG" "$CURSOR_MCP_CONFIG.backup.$(date +%Y%m%d_%H%M%S)"

  # Обновляем конфигурацию
  if [ -n "$auth_header_name" ]; then
    jq --arg service "$service_name" \
       --arg url "$url" \
       --arg header "$auth_header_name" \
       --arg token "$token" '
      .mcpServers[$service] = {
        "url": $url,
        "headers": {
          ($header): $token
        }
      }
    ' "$CURSOR_MCP_CONFIG" > "$CURSOR_MCP_CONFIG.tmp"
  else
    jq --arg service "$service_name" \
       --arg url "$url" '
      .mcpServers[$service] = {
        "url": $url,
        "headers": {}
      }
    ' "$CURSOR_MCP_CONFIG" > "$CURSOR_MCP_CONFIG.tmp"
  fi

  mv "$CURSOR_MCP_CONFIG.tmp" "$CURSOR_MCP_CONFIG"
  print_success "Конфигурация Cursor обновлена"
}

# Настройка Supabase
setup_supabase() {
  print_header "Настройка Supabase MCP"

  echo "Откройте в браузере:"
  echo "  https://supabase.com/dashboard/project/bxxxzrazctnkgymywmsq/auth/advanced?showConnect=true&connectTab=mcp"
  echo ""
  echo "1. Нажмите 'Generate Token'"
  echo "2. Скопируйте токен"
  echo ""

  read -p "Введите Supabase MCP токен: " SUPABASE_TOKEN

  if [ -z "$SUPABASE_TOKEN" ]; then
    print_error "Токен не указан"
    return 1
  fi

  save_token_to_bitwarden "Supabase" "$SUPABASE_TOKEN" \
    "https://supabase.com/dashboard/project/bxxxzrazctnkgymywmsq" \
    "Токен для подключения Supabase MCP к Cursor IDE.\nПроект: dropshipping-system"

  update_mcp_config "Supabase" "https://mcp.supabase.com/mcp" \
    "Authorization" "Bearer $SUPABASE_TOKEN"

  print_success "Supabase MCP настроен"
}

# Настройка Vercel
setup_vercel() {
  print_header "Настройка Vercel MCP"

  echo "Получите токен из Vercel Dashboard:"
  echo "  https://vercel.com/account/tokens"
  echo ""
  echo "1. Нажмите 'Create Token'"
  echo "2. Дайте имя токену (например, 'Cursor MCP')"
  echo "3. Скопируйте токен"
  echo ""

  read -p "Введите Vercel токен: " VERCEL_TOKEN

  if [ -z "$VERCEL_TOKEN" ]; then
    print_error "Токен не указан"
    return 1
  fi

  save_token_to_bitwarden "Vercel" "$VERCEL_TOKEN" \
    "https://vercel.com/account/tokens" \
    "Токен для подключения Vercel MCP к Cursor IDE.\nПроект: dropshipping-system"

  update_mcp_config "Vercel" "https://mcp.vercel.com" \
    "Authorization" "Bearer $VERCEL_TOKEN"

  print_success "Vercel MCP настроен"
}

# Настройка Browserbase
setup_browserbase() {
  print_header "Настройка Browserbase MCP"

  echo "Получите API ключ из Browserbase Dashboard:"
  echo "  https://www.browserbase.com/settings/api"
  echo ""
  echo "1. Скопируйте API Key"
  echo ""

  read -p "Введите Browserbase API Key: " BROWSERBASE_KEY

  if [ -z "$BROWSERBASE_KEY" ]; then
    print_error "API Key не указан"
    return 1
  fi

  save_token_to_bitwarden "Browserbase" "$BROWSERBASE_KEY" \
    "https://www.browserbase.com/settings/api" \
    "API ключ для подключения Browserbase к Cursor IDE.\nПроект: dropshipping-system"

  # Browserbase использует команду npx, а не URL
  cp "$CURSOR_MCP_CONFIG" "$CURSOR_MCP_CONFIG.backup.$(date +%Y%m%d_%H%M%S)"

  jq --arg key "$BROWSERBASE_KEY" '
    .mcpServers.Browserbase = {
      "command": "npx",
      "args": [
        "-y",
        "@browserbasehq/mcp-server-browserbase"
      ],
      "env": {
        "BROWSERBASE_API_KEY": $key
      }
    }
  ' "$CURSOR_MCP_CONFIG" > "$CURSOR_MCP_CONFIG.tmp"

  mv "$CURSOR_MCP_CONFIG.tmp" "$CURSOR_MCP_CONFIG"

  print_success "Browserbase MCP настроен"
}

# Настройка Hugging Face
setup_huggingface() {
  print_header "Настройка Hugging Face MCP"

  echo "Получите токен из Hugging Face:"
  echo "  https://huggingface.co/settings/tokens"
  echo ""
  echo "1. Нажмите 'New token'"
  echo "2. Выберите 'Read' или 'Write' права"
  echo "3. Скопируйте токен"
  echo ""

  read -p "Введите Hugging Face токен: " HF_TOKEN

  if [ -z "$HF_TOKEN" ]; then
    print_error "Токен не указан"
    return 1
  fi

  save_token_to_bitwarden "Hugging Face" "$HF_TOKEN" \
    "https://huggingface.co/settings/tokens" \
    "Токен для подключения Hugging Face к Cursor IDE.\nПроект: dropshipping-system"

  # Hugging Face использует переменную окружения
  cp "$CURSOR_MCP_CONFIG" "$CURSOR_MCP_CONFIG.backup.$(date +%Y%m%d_%H%M%S)"

  jq --arg token "$HF_TOKEN" '
    .mcpServers["Hugging Face"] = {
      "command": "npx",
      "args": [
        "-y",
        "@huggingface/mcp-server"
      ],
      "env": {
        "HF_TOKEN": $token
      }
    }
  ' "$CURSOR_MCP_CONFIG" > "$CURSOR_MCP_CONFIG.tmp"

  mv "$CURSOR_MCP_CONFIG.tmp" "$CURSOR_MCP_CONFIG"

  print_success "Hugging Face MCP настроен"
}

# Настройка Notion
setup_notion() {
  print_header "Настройка Notion MCP"

  echo "Получите Integration Token из Notion:"
  echo "  https://www.notion.so/my-integrations"
  echo ""
  echo "1. Нажмите '+ New integration'"
  echo "2. Дайте имя (например, 'Cursor MCP')"
  echo "3. Выберите workspace"
  echo "4. Скопируйте 'Internal Integration Token'"
  echo ""

  read -p "Введите Notion Integration Token: " NOTION_TOKEN

  if [ -z "$NOTION_TOKEN" ]; then
    print_error "Токен не указан"
    return 1
  fi

  save_token_to_bitwarden "Notion" "$NOTION_TOKEN" \
    "https://www.notion.so/my-integrations" \
    "Integration Token для подключения Notion MCP к Cursor IDE.\nПроект: dropshipping-system"

  # Notion использует переменную окружения
  cp "$CURSOR_MCP_CONFIG" "$CURSOR_MCP_CONFIG.backup.$(date +%Y%m%d_%H%M%S)"

  jq --arg token "$NOTION_TOKEN" '
    .mcpServers.Notion = {
      "command": "npx",
      "args": [
        "-y",
        "@notionhq/mcp-server-notion"
      ],
      "env": {
        "NOTION_API_KEY": $token
      }
    }
  ' "$CURSOR_MCP_CONFIG" > "$CURSOR_MCP_CONFIG.tmp"

  mv "$CURSOR_MCP_CONFIG.tmp" "$CURSOR_MCP_CONFIG"

  print_success "Notion MCP настроен"
}

# Настройка Figma
setup_figma() {
  print_header "Настройка Figma MCP"

  echo "Получите Personal Access Token из Figma:"
  echo "  https://www.figma.com/settings"
  echo ""
  echo "1. Прокрутите до 'Personal access tokens'"
  echo "2. Нажмите 'Generate new token'"
  echo "3. Дайте имя токену (например, 'Cursor MCP')"
  echo "4. Скопируйте токен"
  echo ""

  read -p "Введите Figma Personal Access Token: " FIGMA_TOKEN

  if [ -z "$FIGMA_TOKEN" ]; then
    print_error "Токен не указан"
    return 1
  fi

  save_token_to_bitwarden "Figma" "$FIGMA_TOKEN" \
    "https://www.figma.com/settings" \
    "Personal Access Token для подключения Figma MCP к Cursor IDE.\nПроект: dropshipping-system"

  update_mcp_config "Figma" "https://mcp.figma.com/mcp" \
    "X-Figma-Token" "$FIGMA_TOKEN"

  print_success "Figma MCP настроен"
}

# Главная функция
main() {
  local service="${1:-menu}"

  print_header "Настройка MCP сервисов для Cursor IDE"

  check_dependencies
  check_bitwarden_status

  echo ""

  case "$service" in
    supabase)
      setup_supabase
      ;;
    vercel)
      setup_vercel
      ;;
    browserbase)
      setup_browserbase
      ;;
    huggingface|hf)
      setup_huggingface
      ;;
    notion)
      setup_notion
      ;;
    figma)
      setup_figma
      ;;
    all)
      setup_supabase
      setup_vercel
      setup_browserbase
      setup_huggingface
      setup_notion
      setup_figma
      ;;
    menu)
      echo "Выберите сервис для настройки:"
      echo "  1) Supabase"
      echo "  2) Vercel"
      echo "  3) Browserbase"
      echo "  4) Hugging Face"
      echo "  5) Notion"
      echo "  6) Figma"
      echo "  7) Все сервисы"
      echo "  0) Выход"
      echo ""
      read -p "Ваш выбор: " choice

      case "$choice" in
        1) setup_supabase ;;
        2) setup_vercel ;;
        3) setup_browserbase ;;
        4) setup_huggingface ;;
        5) setup_notion ;;
        6) setup_figma ;;
        7)
          setup_supabase
          setup_vercel
          setup_browserbase
          setup_huggingface
          setup_notion
          setup_figma
          ;;
        0) exit 0 ;;
        *) print_error "Неверный выбор" ; exit 1 ;;
      esac
      ;;
    *)
      print_error "Неизвестный сервис: $service"
      echo ""
      echo "Использование: $0 [service_name]"
      echo ""
      echo "Доступные сервисы:"
      echo "  - supabase"
      echo "  - vercel"
      echo "  - browserbase"
      echo "  - huggingface (или hf)"
      echo "  - notion"
      echo "  - figma"
      echo "  - all (настроить все сервисы)"
      echo "  - menu (интерактивное меню, по умолчанию)"
      exit 1
      ;;
  esac

  echo ""
  print_header "Настройка завершена"

  print_success "Все сервисы настроены"
  echo ""
  echo "📌 Следующие шаги:"
  echo "  1. Перезапустите Cursor IDE"
  echo "  2. MCP серверы будут доступны автоматически"
  echo "  3. Токены безопасно хранятся в Bitwarden"
  echo ""
  echo "📚 Документация:"
  echo "  - docs/CURSOR_MCP_SETUP.md - полная инструкция"
  echo "  - docs/SECRETS_MANAGEMENT.md - управление секретами"
  echo ""
  echo "🔄 Для синхронизации токенов из Bitwarden:"
  echo "  ./scripts/sync_cursor_mcp_from_bitwarden.sh"
}

main "$@"

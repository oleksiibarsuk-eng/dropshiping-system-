#!/usr/bin/env bash

# Скрипт для безопасной настройки Supabase MCP в Cursor с использованием Bitwarden
# Использование: ./scripts/setup_supabase_mcp.sh

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CURSOR_MCP_CONFIG="$HOME/.cursor/mcp.json"

echo "🔐 Настройка Supabase MCP с использованием Bitwarden"
echo "===================================================="
echo ""

# Проверка установки Bitwarden CLI
if ! command -v bw &> /dev/null; then
  echo "❌ Bitwarden CLI не установлен"
  echo ""
  echo "Установите с помощью:"
  echo "  macOS: brew install bitwarden-cli"
  echo "  Linux: snap install bw"
  echo "  npm: npm install -g @bitwarden/cli"
  exit 1
fi

echo "✅ Bitwarden CLI установлен"
echo ""

# Проверка статуса Bitwarden
BW_STATUS=$(bw status | jq -r '.status')

if [ "$BW_STATUS" = "unauthenticated" ]; then
  echo "⚠️  Необходимо войти в Bitwarden CLI"
  echo ""
  echo "Выполните в терминале:"
  echo "  bw login"
  echo ""
  echo "После авторизации запустите этот скрипт снова."
  exit 1
fi

if [ "$BW_STATUS" = "locked" ]; then
  echo "🔓 Разблокируйте Bitwarden хранилище"
  echo ""
  echo "Введите ваш мастер-пароль:"
  BW_SESSION=$(bw unlock --raw)
  export BW_SESSION
  echo ""
  echo "✅ Bitwarden разблокирован"
else
  echo "✅ Bitwarden уже разблокирован"
fi

echo ""
echo "📋 Получение Supabase MCP токена из Dashboard"
echo ""
echo "Откройте в браузере:"
echo "  https://supabase.com/dashboard/project/bxxxzrazctnkgymywmsq/auth/advanced?showConnect=true&connectTab=mcp"
echo ""
echo "1. Нажмите кнопку 'Generate Token' или 'Connect'"
echo "2. Скопируйте сгенерированный токен"
echo ""

read -p "Введите Supabase MCP токен: " SUPABASE_MCP_TOKEN

if [ -z "$SUPABASE_MCP_TOKEN" ]; then
  echo "❌ Токен не указан"
  exit 1
fi

echo ""
echo "💾 Сохранение токена в Bitwarden..."

# Проверка существования записи
ITEM_ID=$(bw list items --search "Supabase MCP Token" 2>/dev/null | jq -r '.[0].id // empty')

if [ -n "$ITEM_ID" ]; then
  echo "⚠️  Запись 'Supabase MCP Token' уже существует"
  read -p "Обновить существующий токен? (y/n): " UPDATE_TOKEN

  if [ "$UPDATE_TOKEN" != "y" ]; then
    echo "Отменено"
    exit 0
  fi

  # Получаем существующую запись
  ITEM=$(bw get item "$ITEM_ID")

  # Обновляем токен
  UPDATED_ITEM=$(echo "$ITEM" | jq --arg token "$SUPABASE_MCP_TOKEN" '.login.password = $token')

  # Сохраняем обновленную запись
  echo "$UPDATED_ITEM" | bw encode | bw edit item "$ITEM_ID" > /dev/null

  echo "✅ Токен обновлен в Bitwarden"
else
  # Создаем новую запись
  BW_ITEM=$(cat <<EOF
{
  "organizationId": null,
  "folderId": null,
  "type": 1,
  "name": "Supabase MCP Token",
  "notes": "Токен для подключения Supabase MCP к Cursor IDE.\nПроект: dropshipping-system\nДата создания: $(date '+%Y-%m-%d')",
  "favorite": false,
  "login": {
    "username": "dropshipping-system",
    "password": "$SUPABASE_MCP_TOKEN",
    "totp": null,
    "uris": [
      {
        "match": null,
        "uri": "https://supabase.com/dashboard/project/bxxxzrazctnkgymywmsq"
      }
    ]
  }
}
EOF
)

  echo "$BW_ITEM" | bw encode | bw create item > /dev/null

  echo "✅ Токен сохранен в Bitwarden"
fi

# Синхронизация с сервером
bw sync > /dev/null
echo "✅ Синхронизация с Bitwarden завершена"

echo ""
echo "📝 Обновление конфигурации Cursor MCP..."

# Создаем резервную копию
cp "$CURSOR_MCP_CONFIG" "$CURSOR_MCP_CONFIG.backup.$(date +%Y%m%d_%H%M%S)"

# Обновляем конфигурацию с использованием jq
jq --arg token "$SUPABASE_MCP_TOKEN" '
  .mcpServers.Supabase.headers = {
    "Authorization": ("Bearer " + $token)
  }
' "$CURSOR_MCP_CONFIG" > "$CURSOR_MCP_CONFIG.tmp"

mv "$CURSOR_MCP_CONFIG.tmp" "$CURSOR_MCP_CONFIG"

echo "✅ Конфигурация Cursor обновлена"
echo ""
echo "🎉 Настройка завершена!"
echo ""
echo "📌 Следующие шаги:"
echo "  1. Перезапустите Cursor IDE"
echo "  2. MCP сервер Supabase будет доступен автоматически"
echo "  3. Токен безопасно хранится в Bitwarden"
echo ""
echo "⚠️  Важно:"
echo "  - Токен не хранится в репозитории"
echo "  - Резервная копия конфигурации: $CURSOR_MCP_CONFIG.backup.*"
echo "  - Для обновления токена запустите этот скрипт снова"
echo ""
echo "🔄 Для автоматического получения токена из Bitwarden при запуске Cursor,"
echo "используйте скрипт: ./scripts/sync_cursor_mcp_from_bitwarden.sh"

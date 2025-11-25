#!/usr/bin/env bash

# Скрипт для автоматической синхронизации токенов из Bitwarden в конфигурацию Cursor MCP
# Использование: ./scripts/sync_cursor_mcp_from_bitwarden.sh
#
# Можно добавить в ~/.zshrc или ~/.bashrc для автоматической синхронизации:
#   alias cursor-mcp-sync='~/path/to/scripts/sync_cursor_mcp_from_bitwarden.sh'

set -e

CURSOR_MCP_CONFIG="$HOME/.cursor/mcp.json"

# Проверка установки необходимых утилит
if ! command -v bw &> /dev/null; then
  echo "❌ Bitwarden CLI не установлен"
  exit 1
fi

if ! command -v jq &> /dev/null; then
  echo "❌ jq не установлен (brew install jq)"
  exit 1
fi

# Проверка статуса Bitwarden
BW_STATUS=$(bw status | jq -r '.status')

if [ "$BW_STATUS" = "unauthenticated" ]; then
  echo "❌ Необходимо войти в Bitwarden CLI (bw login)"
  exit 1
fi

if [ "$BW_STATUS" = "locked" ]; then
  # Проверяем переменную окружения BW_SESSION
  if [ -z "$BW_SESSION" ]; then
    echo "❌ Bitwarden заблокирован. Разблокируйте хранилище:"
    echo "  export BW_SESSION=\$(bw unlock --raw)"
    exit 1
  fi
fi

# Получаем токен из Bitwarden
echo "🔍 Получение токена из Bitwarden..."
SUPABASE_MCP_TOKEN=$(bw list items --search "Supabase MCP Token" | jq -r '.[0].login.password // empty')

if [ -z "$SUPABASE_MCP_TOKEN" ]; then
  echo "❌ Токен не найден в Bitwarden"
  echo "Запустите setup_supabase_mcp.sh для первоначальной настройки"
  exit 1
fi

echo "✅ Токен получен из Bitwarden"

# Проверяем текущий токен в конфигурации
CURRENT_TOKEN=$(jq -r '.mcpServers.Supabase.headers.Authorization // empty' "$CURSOR_MCP_CONFIG" | sed 's/Bearer //')

if [ "$CURRENT_TOKEN" = "$SUPABASE_MCP_TOKEN" ]; then
  echo "✅ Токен в конфигурации актуален"
  exit 0
fi

# Обновляем конфигурацию
echo "🔄 Обновление конфигурации Cursor..."

# Создаем резервную копию
cp "$CURSOR_MCP_CONFIG" "$CURSOR_MCP_CONFIG.backup"

# Обновляем конфигурацию
jq --arg token "$SUPABASE_MCP_TOKEN" '
  .mcpServers.Supabase.headers = {
    "Authorization": ("Bearer " + $token)
  }
' "$CURSOR_MCP_CONFIG" > "$CURSOR_MCP_CONFIG.tmp"

mv "$CURSOR_MCP_CONFIG.tmp" "$CURSOR_MCP_CONFIG"

echo "✅ Конфигурация обновлена"
echo ""
echo "⚠️  Перезапустите Cursor IDE для применения изменений"

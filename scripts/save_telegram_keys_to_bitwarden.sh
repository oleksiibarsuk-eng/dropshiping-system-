#!/usr/bin/env bash
set -euo pipefail

# Скрипт для сохранения Telegram Bot ключей в Bitwarden
# Использование: ./save_telegram_keys_to_bitwarden.sh <BOT_TOKEN> <CHAT_ID> [GROUP_CHAT_IDS]

check_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Error: Required command '$1' is not installed."
    exit 1
  fi
}

check_cmd bw
check_cmd jq

if [ -z "${BW_SESSION:-}" ]; then
  echo "Error: BW_SESSION is not set."
  echo "Run: export BW_SESSION=\$(bw unlock --raw)"
  exit 1
fi

ITEM_NAME="Telegram Bot"

# Функция для обновления поля в Bitwarden
update_field() {
  local FIELD_NAME="$1"
  local FIELD_VALUE="$2"
  
  echo "Updating ${FIELD_NAME}..."
  
  # Получаем текущий item
  ITEM_JSON=$(bw get item "$ITEM_NAME" 2>/dev/null || echo "{}")
  
  if [ "$ITEM_JSON" = "{}" ]; then
    echo "Item '$ITEM_NAME' not found. Creating new item..."
    echo "Please create item '$ITEM_NAME' manually in Bitwarden first, then run this script again."
    exit 1
  fi
  
  # Проверяем, существует ли поле
  FIELD_EXISTS=$(echo "$ITEM_JSON" | jq -r ".fields[]? | select(.name==\"$FIELD_NAME\") | .name" || echo "")
  
  if [ -z "$FIELD_EXISTS" ]; then
    echo "Field '$FIELD_NAME' not found. Adding new field..."
    # Добавляем новое поле
    UPDATED_JSON=$(echo "$ITEM_JSON" | jq --arg name "$FIELD_NAME" --arg value "$FIELD_VALUE" \
      '.fields += [{"name": $name, "value": $value, "type": 0}]')
  else
    echo "Field '$FIELD_NAME' exists. Updating value..."
    # Обновляем существующее поле
    UPDATED_JSON=$(echo "$ITEM_JSON" | jq --arg name "$FIELD_NAME" --arg value "$FIELD_VALUE" \
      '(.fields[]? | select(.name == $name) | .value) = $value')
  fi
  
  # Сохраняем обновлённый item
  echo "$UPDATED_JSON" | bw encode | bw edit item "$(echo "$ITEM_JSON" | jq -r '.id')" > /dev/null 2>&1
  
  if [ $? -eq 0 ]; then
    echo "✅ ${FIELD_NAME} updated successfully"
  else
    echo "❌ Failed to update ${FIELD_NAME}"
    return 1
  fi
}

# Параметры командной строки
if [ $# -lt 2 ]; then
  echo "Usage: $0 <BOT_TOKEN> <CHAT_ID> [GROUP_CHAT_IDS]"
  echo ""
  echo "Example:"
  echo "  $0 '123456789:ABCdefGHIjklMNOpqrsTUVwxyz' '123456789' '-987654321:Alerts,-876543210:Errors'"
  echo ""
  echo "Note:"
  echo "  - BOT_TOKEN: Token from BotFather (starts with numbers)"
  echo "  - CHAT_ID: Your personal chat ID (positive number)"
  echo "  - GROUP_CHAT_IDS: Optional, comma-separated list of group chat IDs and their purposes"
  echo "    Format: 'chat_id1:purpose1,chat_id2:purpose2'"
  exit 1
fi

BOT_TOKEN="${1:-}"
CHAT_ID="${2:-}"
GROUP_CHAT_IDS="${3:-}"

if [ -z "$BOT_TOKEN" ] || [ -z "$CHAT_ID" ]; then
  echo "Error: BOT_TOKEN and CHAT_ID are required"
  exit 1
fi

# Проверка формата Bot Token (должен содержать двоеточие)
if [[ ! "$BOT_TOKEN" =~ ^[0-9]+:[A-Za-z0-9_-]+$ ]]; then
  echo "Warning: Bot Token format might be incorrect. Expected format: '123456789:ABCdefGHIjklMNOpqrsTUVwxyz'"
  read -p "Continue anyway? (y/n) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 1
  fi
fi

echo "Saving Telegram Bot keys to Bitwarden..."
echo "Item name: $ITEM_NAME"
echo ""

update_field "BOT_TOKEN" "$BOT_TOKEN"
update_field "CHAT_ID" "$CHAT_ID"

if [ -n "$GROUP_CHAT_IDS" ]; then
  update_field "GROUP_CHAT_IDS" "$GROUP_CHAT_IDS"
fi

echo ""
echo "✅ All Telegram Bot keys saved to Bitwarden!"
echo ""
echo "Next steps:"
echo "  1. Test bot by sending a message:"
echo "     curl -X POST \"https://api.telegram.org/bot${BOT_TOKEN}/sendMessage\" \\"
echo "       -d \"chat_id=${CHAT_ID}&text=Test message\""
echo "  2. Configure notification structure in n8n workflows"
echo "  3. Set up notification types (errors, limits, orders, prices, availability, daily reports)"


#!/usr/bin/env bash
set -euo pipefail

# Скрипт для автоматического добавления всех доступных API ключей в Bitwarden
# Использование: ./scripts/add_openai_key_to_bitwarden.sh
# 
# Скрипт проверяет:
# 1. Переменные окружения
# 2. .env файл (если существует)
# 
# И добавляет все найденные ключи в соответствующие записи Bitwarden
#
# ВНИМАНИЕ: НЕ добавляйте реальные API ключи в этот скрипт!
# Ключи должны браться только из переменных окружения или .env файла.
# Файл .env должен быть в .gitignore и никогда не коммититься в репозиторий.

# Хардкоженные ключи (только для примера, не использовать реальные ключи!)
declare -A HARDCODED_KEYS=(
    # Пример структуры (НЕ использовать реальные ключи):
    # ["OPENAI_API_KEY"]="sk-..."
)

# Маппинг переменных окружения -> Bitwarden (ITEM_NAME, FIELD_NAME)
# Формат: "ENV_VAR|ITEM_NAME|FIELD_NAME|FIELD_TYPE"
# FIELD_TYPE: 0 = text, 1 = hidden
declare -a API_MAPPINGS=(
    "OPENAI_API_KEY|OpenAI API|API_KEY|1"
    "ANTHROPIC_API_KEY|Claude API|API_KEY|1"
    "DEEPSEEK_API_KEY|DeepSeek API|API_KEY|1"
    "OPENROUTER_API_KEY|OpenRouter API|API_KEY|1"
    "OLLAMA_BASE_URL|Ollama Base URL|OLLAMA_BASE_URL|0"
    "EBAY_APP_ID|eBay PROD|APP_ID|1"
    "EBAY_CERT_ID|eBay PROD|CERT_ID|1"
    "EBAY_DEV_ID|eBay PROD|DEV_ID|1"
    "SHOPIFY_API_KEY|Shopify Main Store|API_KEY|1"
    "SHOPIFY_PASSWORD|Shopify Main Store|API_PASSWORD|1"
    "SUPABASE_URL|Supabase Main|URL|0"
    "SUPABASE_ANON_KEY|Supabase Main|ANON_KEY|1"
    "SUPABASE_SERVICE_ROLE_KEY|Supabase Main|SERVICE_ROLE_KEY|1"
    "BINANCE_API_KEY|Binance|API_KEY|1"
    "BINANCE_API_SECRET|Binance|API_SECRET|1"
    "GOOGLE_API_KEY|Google API|API_KEY|1"
    "GOOGLE_CLIENT_ID|Google API|CLIENT_ID|1"
    "GOOGLE_CLIENT_SECRET|Google API|CLIENT_SECRET|1"
    "GOOGLE_OAUTH_TOKEN|Google API|OAUTH_TOKEN|1"
    "CHROME_EXTENSION_ID|Chrome Extension|EXTENSION_ID|0"
    "CHROME_CLIENT_ID|Chrome Extension|CLIENT_ID|1"
    "CHROME_CLIENT_SECRET|Chrome Extension|CLIENT_SECRET|1"
)

# Проверка наличия Bitwarden CLI
if ! command -v bw >/dev/null 2>&1; then
    echo "❌ Bitwarden CLI не установлен."
    echo "Установите его: https://bitwarden.com/help/cli/"
    exit 1
fi

# Проверка наличия jq
if ! command -v jq >/dev/null 2>&1; then
    echo "❌ jq не установлен."
    echo "Установите его: brew install jq (macOS) или apt-get install jq (Linux)"
    exit 1
fi

# Функция для получения значения переменной окружения
get_env_value() {
    local env_var="$1"
    # Сначала проверяем переменные окружения
    if [ -n "${!env_var:-}" ]; then
        echo "${!env_var}"
        return 0
    fi
    # Затем проверяем .env файл
    if [ -f ".env" ]; then
        local value=$(grep "^${env_var}=" .env 2>/dev/null | cut -d'=' -f2- | sed 's/^"//;s/"$//' | head -1)
        if [ -n "$value" ]; then
            echo "$value"
            return 0
        fi
    fi
    # Наконец проверяем хардкоженные значения
    if [ -n "${HARDCODED_KEYS[$env_var]:-}" ]; then
        echo "${HARDCODED_KEYS[$env_var]}"
        return 0
    fi
    return 1
}

# Функция для добавления/обновления поля в Bitwarden
add_or_update_field() {
    local item_name="$1"
    local field_name="$2"
    local field_value="$3"
    local field_type="${4:-1}"  # По умолчанию hidden (1)
    
    if [ -z "$field_value" ]; then
        return 1
    fi
    
    # Проверка существования записи
    local existing_item=$(bw list items --search "$item_name" 2>/dev/null | jq -r ".[] | select(.name==\"$item_name\") | .id" | head -1)
    
    if [ -n "$existing_item" ]; then
        # Запись существует, обновляем
        local current_item=$(bw get item "$existing_item")
        local has_field=$(echo "$current_item" | jq -r ".fields[]? | select(.name==\"$field_name\") | .name" | head -1)
        
        if [ -n "$has_field" ]; then
            # Поле существует, обновляем
            local updated_item=$(echo "$current_item" | jq --arg val "$field_value" \
                '.fields = (.fields | map(if .name == "'"$field_name"'" then .value = $val else . end))')
        else
            # Поле не существует, добавляем
            local updated_item=$(echo "$current_item" | jq --arg val "$field_value" --argjson type "$field_type" \
                '.fields += [{"name": "'"$field_name"'", "value": $val, "type": $type}]')
        fi
        
        echo "$updated_item" | bw edit item "$existing_item" >/dev/null 2>&1
        return $?
    else
        # Запись не существует, создаём через jq для правильного экранирования
        local current_date=$(date +%Y-%m-%d)
        local new_item=$(jq -n \
            --arg name "$item_name" \
            --arg field_name "$field_name" \
            --arg field_value "$field_value" \
            --argjson field_type "$field_type" \
            --arg date "$current_date" \
            '{
              "organizationId": null,
              "folderId": null,
              "type": 1,
              "name": $name,
              "notes": "API ключи для системы дропшиппинга",
              "favorite": false,
              "fields": [
                {
                  "name": $field_name,
                  "value": $field_value,
                  "type": $field_type
                },
                {
                  "name": "Статус",
                  "value": "подключено",
                  "type": 0
                },
                {
                  "name": "Дата последней проверки",
                  "value": $date,
                  "type": 0
                },
                {
                  "name": "Дата последней ротации",
                  "value": $date,
                  "type": 0
                }
              ],
              "login": null,
              "secureNote": null,
              "card": null,
              "identity": null
            }')
        echo "$new_item" | bw create item >/dev/null 2>&1
        return $?
    fi
}

# Проверка сессии Bitwarden
if [ -z "${BW_SESSION:-}" ]; then
    echo "🔓 Разблокировка Bitwarden..."
    export BW_SESSION=$(bw unlock --raw)
    if [ -z "$BW_SESSION" ]; then
        echo "❌ Не удалось разблокировать Bitwarden"
        exit 1
    fi
    echo "✅ Bitwarden разблокирован"
fi

# Проверка синхронизации
echo "🔄 Синхронизация с Bitwarden..."
bw sync >/dev/null 2>&1 || true

echo ""
echo "🔍 Поиск доступных API ключей..."
echo ""

# Загружаем .env файл если существует
if [ -f ".env" ]; then
    echo "📄 Найден .env файл, загружаю переменные..."
    set -a
    source .env 2>/dev/null || true
    set +a
fi

# Счетчики
added_count=0
skipped_count=0
failed_count=0

# Обрабатываем каждый маппинг
for mapping in "${API_MAPPINGS[@]}"; do
    IFS='|' read -r env_var item_name field_name field_type <<< "$mapping"
    
    # Получаем значение
    if value=$(get_env_value "$env_var"); then
        echo -n "🔑 $env_var → $item_name/$field_name... "
        
        if add_or_update_field "$item_name" "$field_name" "$value" "$field_type"; then
            echo "✅"
            ((added_count++))
        else
            echo "❌"
            ((failed_count++))
        fi
    else
        echo "⏭️  $env_var → пропущен (не найден)"
        ((skipped_count++))
    fi
done

# Итоговая статистика
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📊 Итоги:"
echo "   ✅ Добавлено/обновлено: $added_count"
echo "   ⏭️  Пропущено: $skipped_count"
echo "   ❌ Ошибок: $failed_count"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ $added_count -gt 0 ]; then
    echo "✅ Ключи успешно добавлены в Bitwarden!"
    echo ""
    echo "💡 Следующие шаги:"
    echo "   1. Проверьте записи в Bitwarden"
    echo "   2. Синхронизируйте .env файл: ./scripts/sync_env.sh"
else
    echo "⚠️  Не найдено ключей для добавления"
    echo "   Проверьте переменные окружения или .env файл"
fi


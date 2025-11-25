# Добавление OpenAI API ключа в Bitwarden

## Инструкция

### Вариант 1: Через Bitwarden Web/Desktop приложение

1. Откройте Bitwarden (веб-версия или десктопное приложение)
2. Создайте новую запись или найдите существующую "OpenAI API"
3. Заполните следующие поля:

**Название записи:** `OpenAI API`

**Поля:**
- **API_KEY** (Custom Field, Hidden): `[ваш OpenAI API ключ, начинается с sk-]`
- **Лимит бюджета** (Custom Field, Text): `[укажите лимит] USD/месяц`
- **Статус** (Custom Field, Text): `подключено`
- **Дата последней проверки** (Custom Field, Text): `[текущая дата]`
- **Дата последней ротации** (Custom Field, Text): `[текущая дата]`
- **Ответственный** (Custom Field, Text): `[ваше имя]`

**Примечания:**
- Ключ начинается с `sk-` (для обычных ключей) или `sk-admin-` (для admin ключей)
- Храните ключ в скрытом поле (Hidden) для безопасности
- Никогда не коммитьте реальные ключи в репозиторий

### Вариант 2: Через Bitwarden CLI

Если у вас установлен Bitwarden CLI (`bw`), выполните следующие команды:

```bash
# 1. Разблокируйте Bitwarden
export BW_SESSION=$(bw unlock --raw)

# 2. Создайте или обновите запись
# Если запись уже существует, сначала получите её ID:
ITEM_ID=$(bw get item "OpenAI API" | jq -r '.id')

# 3. Создайте JSON для обновления записи
cat > /tmp/openai_item.json << 'EOF'
{
  "fields": [
    {
      "name": "API_KEY",
      "value": "YOUR_OPENAI_API_KEY_HERE",
      "type": 1
    },
    {
      "name": "Статус",
      "value": "подключено",
      "type": 0
    },
    {
      "name": "Дата последней проверки",
      "value": "2025-11-24",
      "type": 0
    },
    {
      "name": "Дата последней ротации",
      "value": "2025-11-24",
      "type": 0
    }
  ]
}
EOF

# 4. Обновите запись
if [ -n "$ITEM_ID" ]; then
  bw edit item "$ITEM_ID" < /tmp/openai_item.json
else
  # Создайте новую запись
  bw create item --folderid "$(bw list folders | jq -r '.[] | select(.name=="Dropshipping System") | .id')" \
    --name "OpenAI API" \
    --notes "OpenAI API ключ для AI агентов" \
    < /tmp/openai_item.json
fi

# 5. Удалите временный файл
rm /tmp/openai_item.json
```

## Проверка

После добавления ключа проверьте, что он доступен:

```bash
# Если используете Bitwarden CLI
export BW_SESSION=$(bw unlock --raw)
bw get item "OpenAI API" | jq -r '.fields[] | select(.name=="API_KEY") | .value'

# Или синхронизируйте .env файл
./scripts/sync_env.sh
cat .env | grep OPENAI_API_KEY
```

## Важно

⚠️ **Безопасность:**
1. Никогда не коммитьте реальные API ключи в репозиторий
2. Убедитесь, что ключ не сохранён в других местах (кроме Bitwarden)
3. Проверьте `.gitignore`, чтобы убедиться, что секреты не попадут в репозиторий
4. Если ключ был случайно закоммичен, немедленно ротируйте его в OpenAI

## Использование ключа

После добавления в Bitwarden, ключ можно использовать:

1. **Через скрипт синхронизации:**
   ```bash
   ./scripts/sync_env.sh
   source .env
   ```

2. **В n8n workflows:** Используйте Bitwarden credentials или переменные окружения

3. **В Supabase Edge Functions:** Установите через Supabase CLI:
   ```bash
   supabase secrets set OPENAI_API_KEY="ваш-ключ"
   ```

## См. также

- [SECRETS_MANAGEMENT.md](SECRETS_MANAGEMENT.md) - Полная документация по управлению секретами
- [config/secrets-structure.md](../config/secrets-structure.md) - Структура хранилища секретов
- [scripts/sync_env.sh](../scripts/sync_env.sh) - Скрипт синхронизации из Bitwarden


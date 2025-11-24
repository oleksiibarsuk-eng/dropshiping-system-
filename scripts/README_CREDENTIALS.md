# Скрипты для сохранения учётных данных в Bitwarden

Этот набор скриптов упрощает сохранение API ключей и токенов в Bitwarden для различных сервисов системы.

## Предварительные требования

1. **Bitwarden CLI** установлен и настроен
   ```bash
   # Установка через Homebrew (macOS)
   brew install bitwarden-cli
   
   # Или через npm
   npm install -g @bitwarden/cli
   ```

2. **jq** установлен (для обработки JSON)
   ```bash
   brew install jq
   ```

3. **BW_SESSION** установлен в окружении
   ```bash
   export BW_SESSION=$(bw unlock --raw)
   ```

## Доступные скрипты

### save_ebay_keys_to_bitwarden.sh

Сохраняет eBay API ключи в Bitwarden.

**Использование:**
```bash
./scripts/save_ebay_keys_to_bitwarden.sh <APP_ID> <DEV_ID> <CERT_ID> [USER_TOKEN]
```

**Пример:**
```bash
./scripts/save_ebay_keys_to_bitwarden.sh \
  'YourAppID' \
  'YourDevID' \
  'YourCertID' \
  'YourUserToken'  # опционально
```

**Требуемый item в Bitwarden:** `eBay PROD`

### save_shopify_keys_to_bitwarden.sh

Сохраняет Shopify API ключи в Bitwarden.

**Использование:**
```bash
./scripts/save_shopify_keys_to_bitwarden.sh <STORE_URL> <API_KEY> <ACCESS_TOKEN> [STORE_ID]
```

**Пример:**
```bash
./scripts/save_shopify_keys_to_bitwarden.sh \
  'yourstore.myshopify.com' \
  'your-api-key' \
  'your-access-token' \
  'store-id'  # опционально
```

**Требуемый item в Bitwarden:** `Shopify Main Store`

### save_autods_keys_to_bitwarden.sh

Сохраняет AutoDS API ключи в Bitwarden.

**Использование:**
```bash
./scripts/save_autods_keys_to_bitwarden.sh <LOGIN> <API_KEY> [CHANNELS]
```

**Пример:**
```bash
./scripts/save_autods_keys_to_bitwarden.sh \
  'your-email@example.com' \
  'your-api-key' \
  'eBay US, Shopify'  # опционально: список подключённых каналов
```

**Требуемый item в Bitwarden:** `AutoDS`

### save_telegram_keys_to_bitwarden.sh

Сохраняет Telegram Bot ключи в Bitwarden.

**Использование:**
```bash
./scripts/save_telegram_keys_to_bitwarden.sh <BOT_TOKEN> <CHAT_ID> [GROUP_CHAT_IDS]
```

**Пример:**
```bash
./scripts/save_telegram_keys_to_bitwarden.sh \
  '123456789:ABCdefGHIjklMNOpqrsTUVwxyz' \
  '123456789' \
  '-987654321:Alerts,-876543210:Errors'  # опционально: список групповых чатов
```

**Требуемый item в Bitwarden:** `Telegram Bot`

**Формат Group Chat IDs:** `chat_id1:purpose1,chat_id2:purpose2`

### get_telegram_chat_id.sh

Вспомогательный скрипт для получения Chat ID из Telegram Bot.

**Использование:**
```bash
./scripts/get_telegram_chat_id.sh <BOT_TOKEN>
```

**Пример:**
```bash
# 1. Сначала отправьте сообщение боту в Telegram
# 2. Затем запустите скрипт
./scripts/get_telegram_chat_id.sh '123456789:ABCdefGHIjklMNOpqrsTUVwxyz'
```

Скрипт автоматически покажет все найденные Chat ID (личные и групповые) с их типами и названиями.

### save_telegram_keys_to_bitwarden.sh

Сохраняет Telegram Bot ключи в Bitwarden.

**Использование:**
```bash
./scripts/save_telegram_keys_to_bitwarden.sh <BOT_TOKEN> <CHAT_ID> [GROUP_CHAT_IDS]
```

**Пример:**
```bash
./scripts/save_telegram_keys_to_bitwarden.sh \
  '123456789:ABCdefGHIjklMNOpqrsTUVwxyz' \
  '123456789' \
  '-987654321:Alerts,-876543210:Errors'  # опционально: список групповых чатов
```

**Формат Group Chat IDs:** `chat_id1:purpose1,chat_id2:purpose2`

**Требуемый item в Bitwarden:** `Telegram Bot`

## Создание items в Bitwarden

Перед использованием скриптов необходимо создать соответствующие items в Bitwarden:

1. Откройте Bitwarden (веб-интерфейс или приложение)
2. Создайте новый item с соответствующим именем:
   - `eBay PROD` для eBay
   - `Shopify Main Store` для Shopify
   - `AutoDS` для AutoDS
   - `Telegram Bot` для Telegram
3. Скрипты автоматически добавят необходимые поля при первом запуске

## Синхронизация с .env

После сохранения ключей в Bitwarden, вы можете синхронизировать их с локальным `.env` файлом:

```bash
make sync-env
```

Или вручную используя скрипт:

```bash
./scripts/sync_env.sh
```

## Безопасность

⚠️ **Важно:**
- Никогда не коммитьте `.env` файлы в Git
- Убедитесь, что `.env` находится в `.gitignore`
- Не передавайте ключи через незащищённые каналы
- Регулярно ротируйте ключи (рекомендуется каждые 90 дней)

## Устранение неполадок

### Ошибка: "BW_SESSION is not set"

```bash
export BW_SESSION=$(bw unlock --raw)
```

### Ошибка: "Item not found"

Создайте соответствующий item в Bitwarden вручную перед запуском скрипта.

### Ошибка: "Required command 'bw' is not installed"

Установите Bitwarden CLI:
```bash
brew install bitwarden-cli
```

### Ошибка: "Required command 'jq' is not installed"

Установите jq:
```bash
brew install jq
```

## См. также

- [docs/SECRETS_MANAGEMENT.md](../docs/SECRETS_MANAGEMENT.md) — управление секретами
- [docs/SETUP_SHOPIFY.md](../docs/SETUP_SHOPIFY.md) — настройка Shopify
- [docs/SETUP_AUTODS.md](../docs/SETUP_AUTODS.md) — настройка AutoDS
- [docs/SETUP_EBAY.md](../docs/SETUP_EBAY.md) — настройка eBay
- [docs/SETUP_TELEGRAM.md](../docs/SETUP_TELEGRAM.md) — настройка Telegram Bot
- [docs/SETUP_TELEGRAM.md](../docs/SETUP_TELEGRAM.md) — настройка Telegram Bot


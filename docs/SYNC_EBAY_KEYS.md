# Синхронизация eBay API ключей

## Обзор

Этот документ описывает процесс получения и синхронизации eBay API ключей из аккаунта разработчика в Bitwarden и локальный `.env` файл.

## Процесс синхронизации

### Шаг 1: Вход в eBay Developers

1. Откройте https://developer.ebay.com/signin
2. Войдите в свой аккаунт разработчика
3. Перейдите в раздел **My Account** → **Keys & Tokens**

### Шаг 2: Получение API ключей

На странице "Keys & Tokens" вы найдёте:

- **App ID (Client ID)** — Application ID
- **Dev ID** — Developer ID  
- **Cert ID (Client Secret)** — Certificate ID
- **User Token** — OAuth токен пользователя (опционально)

### Шаг 3: Сохранение в Bitwarden

#### Вариант A: Автоматическое сохранение через скрипт

```bash
# Убедитесь, что Bitwarden разблокирован
export BW_SESSION=$(bw unlock --raw)

# Запустите скрипт сохранения
./scripts/save_ebay_keys_to_bitwarden.sh "APP_ID" "DEV_ID" "CERT_ID" "USER_TOKEN"
```

#### Вариант B: Ручное сохранение в Bitwarden

1. Откройте Bitwarden
2. Найдите или создайте запись **"eBay PROD"**
3. Добавьте следующие поля:
   - `APP_ID` = [ваш App ID]
   - `DEV_ID` = [ваш Dev ID]
   - `CERT_ID` = [ваш Cert ID]
   - `USER_TOKEN` = [ваш User Token] (опционально)

### Шаг 4: Синхронизация в .env файл

После сохранения в Bitwarden, синхронизируйте ключи в локальный `.env` файл:

```bash
# Убедитесь, что Bitwarden разблокирован
export BW_SESSION=$(bw unlock --raw)

# Запустите синхронизацию
make sync-env
```

Скрипт `sync_env.sh` автоматически извлечёт ключи из Bitwarden и создаст/обновит файл `.env`:

```env
EBAY_APP_ID=your_app_id
EBAY_DEV_ID=your_dev_id
EBAY_CERT_ID=your_cert_id
```

## Структура в Bitwarden

Запись должна называться **"eBay PROD"** и содержать следующие поля:

```
=== eBay PROD ===

Логин: [ваш логин eBay]
APP_ID: [Application ID]
DEV_ID: [Developer ID]
CERT_ID: [Certificate ID]
USER_TOKEN: [OAuth Token] (опционально)
Redirect URI: [URI] (опционально)

Статус: [подключено/тестируется/в проде]
Дата последней проверки: [дата]
Дата последней ротации: [дата]
```

## Проверка синхронизации

После синхронизации проверьте, что ключи правильно сохранены:

```bash
# Проверьте .env файл
cat .env | grep EBAY

# Или проверьте через Bitwarden CLI
bw get item "eBay PROD" | jq '.fields[] | {name, value}'
```

## Устранение неполадок

### Ошибка: "Item 'eBay PROD' not found"

Создайте запись в Bitwarden вручную:
1. Откройте Bitwarden
2. Создайте новую запись с именем **"eBay PROD"**
3. Добавьте необходимые поля
4. Запустите скрипт снова

### Ошибка: "BW_SESSION is not set"

Разблокируйте Bitwarden:
```bash
export BW_SESSION=$(bw unlock --raw)
```

### Ключи не синхронизируются

Проверьте, что имена полей в Bitwarden точно соответствуют:
- `APP_ID` (не `App ID` или `app_id`)
- `DEV_ID` (не `Dev ID` или `dev_id`)
- `CERT_ID` (не `Cert ID` или `cert_id`)

## См. также

- [SECRETS_MANAGEMENT.md](SECRETS_MANAGEMENT.md) - Общее руководство по управлению секретами
- [config/secrets-structure.md](../config/secrets-structure.md) - Структура хранения секретов
- [SETUP_EBAY.md](SETUP_EBAY.md) - Настройка eBay интеграции



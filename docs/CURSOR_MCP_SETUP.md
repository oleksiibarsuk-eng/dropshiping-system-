# Настройка MCP (Model Context Protocol) в Cursor IDE

## Обзор

Model Context Protocol (MCP) позволяет Cursor IDE подключаться к различным внешним сервисам и использовать их функциональность напрямую из IDE. Эта документация описывает безопасную настройку MCP серверов с использованием Bitwarden для хранения токенов.

## ⚠️ Безопасность

**НИКОГДА не храните токены и API ключи:**
- В конфигурационных файлах репозитория
- В открытых документах
- В скриншотах
- В Git коммитах

**ВСЕГДА используйте:**
- Bitwarden или другой менеджер паролей
- Локальные переменные окружения
- Зашифрованные хранилища

## Предварительные требования

### 1. Установка Bitwarden CLI

```bash
# macOS
brew install bitwarden-cli

# Linux
snap install bw

# npm (все платформы)
npm install -g @bitwarden/cli
```

### 2. Авторизация в Bitwarden

```bash
# Войдите в ваш аккаунт
bw login

# Разблокируйте хранилище (после каждой перезагрузки)
export BW_SESSION=$(bw unlock --raw)
```

### 3. Установка jq (для работы скриптов)

```bash
# macOS
brew install jq

# Linux
sudo apt-get install jq
```

## Настройка Supabase MCP

### Автоматическая настройка (рекомендуется)

1. Запустите скрипт настройки:

```bash
./scripts/setup_supabase_mcp.sh
```

2. Следуйте инструкциям:
   - Откройте Dashboard Supabase: [Ваш проект → Auth → Advanced → MCP](https://supabase.com/dashboard/project/bxxxzrazctnkgymywmsq/auth/advanced?showConnect=true&connectTab=mcp)
   - Нажмите "Generate Token"
   - Скопируйте токен и вставьте в терминал

3. Скрипт автоматически:
   - Сохранит токен в Bitwarden
   - Обновит конфигурацию Cursor
   - Создаст резервную копию конфигурации

### Ручная настройка

#### Шаг 1: Получение токена из Supabase

1. Откройте [Supabase Dashboard](https://supabase.com/dashboard/project/bxxxzrazctnkgymywmsq/auth/advanced?showConnect=true&connectTab=mcp)
2. Перейдите в раздел **Auth → Advanced → MCP**
3. Нажмите **"Generate Token"**
4. Скопируйте сгенерированный токен

#### Шаг 2: Сохранение токена в Bitwarden

```bash
# Создайте запись в Bitwarden
bw create item <<EOF
{
  "type": 1,
  "name": "Supabase MCP Token",
  "notes": "Токен для подключения Supabase MCP к Cursor IDE",
  "login": {
    "username": "dropshipping-system",
    "password": "YOUR_TOKEN_HERE"
  }
}
EOF

# Синхронизируйте с сервером
bw sync
```

#### Шаг 3: Обновление конфигурации Cursor

Откройте `~/.cursor/mcp.json` и обновите секцию Supabase:

```json
{
  "mcpServers": {
    "Supabase": {
      "url": "https://mcp.supabase.com/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_TOKEN_HERE"
      }
    }
  }
}
```

#### Шаг 4: Перезапуск Cursor

Перезапустите Cursor IDE для применения изменений.

## Синхронизация токенов из Bitwarden

Для автоматического обновления токенов в конфигурации Cursor используйте скрипт:

```bash
./scripts/sync_cursor_mcp_from_bitwarden.sh
```

### Добавление в автозапуск (опционально)

Добавьте в `~/.zshrc` или `~/.bashrc`:

```bash
# Автоматическая синхронизация MCP токенов при запуске терминала
alias cursor-mcp-sync='~/path/to/dropshipping-system/scripts/sync_cursor_mcp_from_bitwarden.sh'

# Или автоматически при каждом запуске терминала
# ~/path/to/dropshipping-system/scripts/sync_cursor_mcp_from_bitwarden.sh
```

## Настройка дополнительных MCP серверов

### Shopify MCP

```bash
# Получите токен из Shopify Admin API
# Admin → Apps → Develop apps → Create app → API credentials

# Сохраните в Bitwarden
bw create item <<EOF
{
  "type": 1,
  "name": "Shopify MCP Token",
  "login": {
    "username": "dropshipping-store",
    "password": "YOUR_SHOPIFY_TOKEN"
  }
}
EOF
```

Добавьте в `~/.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "Shopify": {
      "url": "https://mcp.shopify.com/mcp",
      "headers": {
        "X-Shopify-Access-Token": "YOUR_SHOPIFY_TOKEN"
      }
    }
  }
}
```

### Stripe MCP

```bash
# Получите токен из Stripe Dashboard
# Developers → API keys → Secret key

# Сохраните в Bitwarden
bw create item <<EOF
{
  "type": 1,
  "name": "Stripe MCP Token",
  "login": {
    "username": "dropshipping-system",
    "password": "YOUR_STRIPE_SECRET_KEY"
  }
}
EOF
```

Добавьте в `~/.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "Stripe": {
      "url": "https://mcp.stripe.com/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_STRIPE_SECRET_KEY"
      }
    }
  }
}
```

### PayPal MCP

```bash
# Получите Client ID и Secret из PayPal Developer Dashboard
# Dashboard → My Apps & Credentials → REST API apps

# Сохраните в Bitwarden
bw create item <<EOF
{
  "type": 1,
  "name": "PayPal MCP Credentials",
  "login": {
    "username": "YOUR_CLIENT_ID",
    "password": "YOUR_CLIENT_SECRET"
  }
}
EOF
```

### Webflow MCP

```bash
# Получите API токен из Webflow Dashboard
# Account → API Access → Generate API Token

# Сохраните в Bitwarden
bw create item <<EOF
{
  "type": 1,
  "name": "Webflow MCP Token",
  "login": {
    "username": "dropshipping-site",
    "password": "YOUR_WEBFLOW_TOKEN"
  }
}
EOF
```

Добавьте в `~/.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "Webflow": {
      "url": "https://mcp.webflow.com/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_WEBFLOW_TOKEN"
      }
    }
  }
}
```

## Использование Browser MCP для автоматизации

Для автоматического получения токенов через браузер уже установлен MCP сервер:

```json
{
  "mcpServers": {
    "cursor-browser-extension": {
      "command": "npx",
      "args": [
        "-y",
        "@agentdeskai/browser-tools-mcp@1.2.0"
      ]
    }
  }
}
```

Этот сервер позволяет:
- Автоматизировать вход в сервисы
- Извлекать токены со страниц
- Автоматизировать настройку API ключей

## Структура конфигурации

Полная конфигурация `~/.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "cursor-browser-extension": {
      "command": "npx",
      "args": ["-y", "@agentdeskai/browser-tools-mcp@1.2.0"]
    },
    "GitKraken": {
      "command": "/Users/admin/Library/Application Support/Cursor/User/globalStorage/eamodio.gitlens/gk",
      "type": "stdio",
      "name": "GitKraken",
      "args": ["mcp", "--host=cursor", "--source=gitlens", "--scheme=cursor"],
      "env": {}
    },
    "Supabase": {
      "url": "https://mcp.supabase.com/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_SUPABASE_TOKEN"
      }
    },
    "Vercel": {
      "url": "https://mcp.vercel.com",
      "headers": {}
    },
    "Context7": {
      "url": "https://mcp.context7.com/mcp",
      "headers": {}
    },
    "Figma": {
      "url": "https://mcp.figma.com/mcp",
      "headers": {}
    }
  }
}
```

## Ротация токенов

### Регулярная ротация (рекомендуется каждые 90 дней)

1. Сгенерируйте новый токен в сервисе
2. Запустите скрипт обновления:

```bash
./scripts/setup_supabase_mcp.sh
```

3. Введите новый токен
4. Скрипт автоматически обновит Bitwarden и конфигурацию Cursor

### При подозрении на утечку (немедленно)

1. Отзовите старый токен в Dashboard сервиса
2. Сгенерируйте новый токен
3. Обновите токен в Bitwarden и Cursor
4. Проверьте логи доступа в сервисе

## Проверка работоспособности

После настройки проверьте работу MCP серверов:

1. Откройте Cursor IDE
2. Откройте Command Palette (Cmd+Shift+P)
3. Найдите "MCP: Show Connected Servers"
4. Убедитесь, что все сервера показывают статус "Connected"

## Устранение проблем

### Токен не работает

1. Проверьте срок действия токена в Dashboard сервиса
2. Убедитесь, что токен правильно скопирован (без пробелов)
3. Проверьте формат Authorization header (Bearer vs X-API-Key)

### Bitwarden заблокирован

```bash
# Разблокируйте и экспортируйте сессию
export BW_SESSION=$(bw unlock --raw)

# Проверьте статус
bw status
```

### Конфигурация не применяется

1. Проверьте синтаксис JSON в `~/.cursor/mcp.json`
2. Полностью перезапустите Cursor (не просто окно)
3. Проверьте логи Cursor: Help → Toggle Developer Tools → Console

## Резервное копирование

Скрипты автоматически создают резервные копии:

```bash
~/.cursor/mcp.json.backup.YYYYMMDD_HHMMSS
```

Для восстановления:

```bash
cp ~/.cursor/mcp.json.backup.20250125_120000 ~/.cursor/mcp.json
```

## Безопасные практики

1. **Регулярно обновляйте токены** (каждые 90 дней)
2. **Используйте токены с минимальными правами** (только необходимые scopes)
3. **Мониторьте использование API** через Dashboard сервисов
4. **Храните резервные копии** конфигурации в зашифрованном виде
5. **Не делитесь токенами** даже с членами команды (каждый должен иметь свой)

## Дополнительные ресурсы

- [Cursor MCP Documentation](https://cursor.com/docs/context/mcp)
- [Bitwarden CLI Documentation](https://bitwarden.com/help/cli/)
- [Supabase MCP Guide](https://supabase.com/docs/guides/platform/mcp)
- [SECRETS_MANAGEMENT.md](./SECRETS_MANAGEMENT.md) - общие рекомендации по управлению секретами

## См. также

- [scripts/setup_supabase_mcp.sh](../scripts/setup_supabase_mcp.sh) - скрипт настройки Supabase MCP
- [scripts/sync_cursor_mcp_from_bitwarden.sh](../scripts/sync_cursor_mcp_from_bitwarden.sh) - скрипт синхронизации токенов
- [scripts/link_supabase.sh](../scripts/link_supabase.sh) - скрипт связывания Supabase проекта

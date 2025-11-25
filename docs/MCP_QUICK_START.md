# Быстрый старт: Настройка MCP в Cursor с Bitwarden

## Что это дает?

После настройки вы сможете использовать в Cursor IDE:
- **Supabase** - работа с базой данных напрямую из IDE
- **Vercel** - деплой и управление проектами
- **Browserbase** - автоматизация браузера для тестирования
- **Hugging Face** - доступ к AI моделям
- **Notion** - чтение и обновление документации
- **Figma** - получение дизайн-токенов и компонентов
- **GitKraken** - расширенная работа с Git (уже настроен)

**Все токены безопасно хранятся в Bitwarden и не попадают в репозиторий.**

## Предварительные требования (5 минут)

### 1. Установите Bitwarden CLI

```bash
# macOS
brew install bitwarden-cli

# Linux
snap install bw

# npm (универсально)
npm install -g @bitwarden/cli
```

### 2. Войдите в Bitwarden

```bash
# Войдите в ваш аккаунт (один раз)
bw login

# Разблокируйте хранилище (после каждой перезагрузки)
export BW_SESSION=$(bw unlock --raw)
```

💡 **Совет**: Добавьте в `~/.zshrc` или `~/.bashrc`:
```bash
# Alias для быстрой разблокировки
alias bwu='export BW_SESSION=$(bw unlock --raw)'
```

### 3. Установите jq (если еще не установлен)

```bash
# macOS
brew install jq

# Linux
sudo apt-get install jq
```

## Быстрая настройка (3 минуты на сервис)

### Вариант 1: Интерактивное меню (рекомендуется)

```bash
./scripts/setup_mcp_services.sh
```

Выберите нужный сервис из меню и следуйте инструкциям.

### Вариант 2: Настройка конкретного сервиса

```bash
# Один сервис
./scripts/setup_mcp_services.sh supabase

# Все сервисы сразу
./scripts/setup_mcp_services.sh all
```

### Вариант 3: Ручная настройка Supabase (основной сервис)

```bash
# Используйте специализированный скрипт
./scripts/setup_supabase_mcp.sh
```

## Получение токенов

### Supabase
1. Откройте: https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/advanced?showConnect=true&connectTab=mcp
2. Нажмите "Generate Token"
3. Скопируйте токен

### Vercel
1. Откройте: https://vercel.com/account/tokens
2. Нажмите "Create Token"
3. Введите имя: "Cursor MCP"
4. Скопируйте токен

### Browserbase
1. Откройте: https://www.browserbase.com/settings/api
2. Скопируйте API Key

### Hugging Face
1. Откройте: https://huggingface.co/settings/tokens
2. Нажмите "New token"
3. Выберите права "Read" или "Write"
4. Скопируйте токен

### Notion
1. Откройте: https://www.notion.so/my-integrations
2. Нажмите "+ New integration"
3. Введите имя: "Cursor MCP"
4. Выберите workspace
5. Скопируйте "Internal Integration Token"
6. **Важно**: Пошарьте нужные страницы с интеграцией (Settings → Connections → Add your integration)

### Figma
1. Откройте: https://www.figma.com/settings
2. Прокрутите до "Personal access tokens"
3. Нажмите "Generate new token"
4. Введите имя: "Cursor MCP"
5. Скопируйте токен

## После настройки

### 1. Перезапустите Cursor IDE

Закройте и откройте Cursor полностью (не просто окно).

### 2. Проверьте подключение

Откройте в Cursor:
- Command Palette (Cmd+Shift+P или Ctrl+Shift+P)
- Найдите: "MCP: Show Connected Servers"
- Убедитесь, что все нужные серверы показывают "Connected"

### 3. Синхронизация токенов

Если вы обновили токены в Bitwarden вручную:

```bash
./scripts/sync_cursor_mcp_from_bitwarden.sh
```

## Автоматизация (опционально)

Добавьте в `~/.zshrc` или `~/.bashrc`:

```bash
# Быстрая разблокировка Bitwarden
alias bwu='export BW_SESSION=$(bw unlock --raw)'

# Синхронизация MCP токенов
alias mcp-sync='~/path/to/dropshipping-system/scripts/sync_cursor_mcp_from_bitwarden.sh'

# Настройка MCP сервисов
alias mcp-setup='~/path/to/dropshipping-system/scripts/setup_mcp_services.sh'
```

## Использование в Cursor

После настройки MCP серверы станут доступны через контекстное меню и Command Palette:

### Примеры использования

**Supabase:**
```
# В чате Cursor
"Покажи все таблицы в базе данных"
"Создай миграцию для добавления поля email"
```

**Notion:**
```
"Найди документацию по API в Notion"
"Обнови статус задачи в Notion"
```

**Figma:**
```
"Получи цвета из дизайн-системы Figma"
"Экспортируй иконки из Figma файла"
```

**Vercel:**
```
"Задеплой текущий проект на Vercel"
"Покажи логи последнего деплоя"
```

## Структура проекта

```
dropshipping-system/
├── scripts/
│   ├── setup_mcp_services.sh      # Универсальный скрипт настройки
│   ├── setup_supabase_mcp.sh      # Специализированный для Supabase
│   └── sync_cursor_mcp_from_bitwarden.sh  # Синхронизация токенов
├── docs/
│   ├── CURSOR_MCP_SETUP.md        # Полная документация
│   ├── MCP_QUICK_START.md         # Это руководство
│   └── SECRETS_MANAGEMENT.md      # Управление секретами
└── ~/.cursor/
    └── mcp.json                   # Конфигурация MCP (автоматически)
```

## Безопасность

### ✅ Правильно
- Токены хранятся в Bitwarden
- Конфигурация в `~/.cursor/mcp.json` (вне репозитория)
- Автоматическое создание резервных копий

### ❌ Неправильно
- Никогда не коммитьте токены в Git
- Не храните токены в `.env` файлах в репозитории
- Не делитесь скриншотами с токенами

## Ротация токенов

Рекомендуется менять токены каждые 90 дней:

```bash
# Запустите скрипт заново для нужного сервиса
./scripts/setup_mcp_services.sh supabase

# Введите новый токен
# Скрипт автоматически обновит Bitwarden и конфигурацию
```

## Устранение проблем

### Токен не работает

1. Проверьте срок действия в Dashboard сервиса
2. Убедитесь, что токен скопирован полностью (без пробелов)
3. Проверьте права доступа токена

### Bitwarden заблокирован

```bash
export BW_SESSION=$(bw unlock --raw)
bw status
```

### MCP сервер не подключается

1. Проверьте логи: Cursor → Help → Toggle Developer Tools → Console
2. Перезапустите Cursor полностью
3. Проверьте синтаксис JSON: `cat ~/.cursor/mcp.json | jq .`

### Конфигурация не применяется

1. Восстановите из резервной копии:
```bash
ls -la ~/.cursor/mcp.json.backup.*
cp ~/.cursor/mcp.json.backup.TIMESTAMP ~/.cursor/mcp.json
```

2. Запустите скрипт настройки заново

## Дополнительные ресурсы

- [CURSOR_MCP_SETUP.md](./CURSOR_MCP_SETUP.md) - Полная документация
- [SECRETS_MANAGEMENT.md](./SECRETS_MANAGEMENT.md) - Управление секретами
- [Cursor MCP Docs](https://cursor.com/docs/context/mcp) - Официальная документация
- [Bitwarden CLI](https://bitwarden.com/help/cli/) - Документация Bitwarden CLI

## Поддержка

Если что-то не работает:

1. Проверьте версии:
```bash
bw --version  # должна быть >= 2024.x.x
jq --version  # должна быть >= 1.6
```

2. Проверьте статус Bitwarden:
```bash
bw status
```

3. Проверьте логи Cursor:
   - Help → Toggle Developer Tools
   - Console → фильтр "MCP"

4. Восстановите из резервной копии и попробуйте снова

---

**Время настройки**: 10-15 минут для всех сервисов
**Сложность**: Легкая
**Требуется**: Bitwarden аккаунт, токены сервисов

🎉 **После настройки у вас будет мощная интеграция Cursor с вашими сервисами без риска утечки токенов!**

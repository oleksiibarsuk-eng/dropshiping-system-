# Настройка Cursor IDE с MCP и Bitwarden

## 🎯 Цель

Безопасная интеграция Cursor IDE с внешними сервисами через Model Context Protocol (MCP) с хранением всех токенов в Bitwarden.

## ✨ Что вы получите

После настройки Cursor сможет работать напрямую с:
- 🗄️ **Supabase** - база данных и аутентификация
- 🚀 **Vercel** - деплой и управление проектами
- 🌐 **Browserbase** - автоматизация браузера
- 🤖 **Hugging Face** - AI модели и датасеты
- 📝 **Notion** - документация и задачи
- 🎨 **Figma** - дизайн-системы и компоненты
- 🔧 **GitKraken** - расширенная работа с Git (уже настроен)

**Все токены надежно защищены и хранятся в Bitwarden!**

## 📋 Быстрый старт

### 1. Установка зависимостей (5 минут)

```bash
# Bitwarden CLI
brew install bitwarden-cli

# jq для работы с JSON
brew install jq

# Войдите в Bitwarden (один раз)
bw login

# Разблокируйте хранилище
export BW_SESSION=$(bw unlock --raw)
```

### 2. Запуск автоматической настройки (3 минуты на сервис)

```bash
# Интерактивное меню
./scripts/setup_mcp_services.sh

# Или конкретный сервис
./scripts/setup_mcp_services.sh supabase

# Или все сервисы сразу
./scripts/setup_mcp_services.sh all
```

### 3. Перезапуск Cursor

Закройте и откройте Cursor полностью для применения изменений.

## 📚 Документация

### Руководства
- [MCP_QUICK_START.md](docs/MCP_QUICK_START.md) - Быстрое руководство с примерами
- [CURSOR_MCP_SETUP.md](docs/CURSOR_MCP_SETUP.md) - Полная документация по настройке
- [SECRETS_MANAGEMENT.md](docs/SECRETS_MANAGEMENT.md) - Управление секретами

### Скрипты
- [setup_mcp_services.sh](scripts/setup_mcp_services.sh) - Универсальный скрипт настройки
- [setup_supabase_mcp.sh](scripts/setup_supabase_mcp.sh) - Настройка Supabase
- [sync_cursor_mcp_from_bitwarden.sh](scripts/sync_cursor_mcp_from_bitwarden.sh) - Синхронизация токенов

## 🔐 Безопасность

### ✅ Правильный подход
1. Токены хранятся только в Bitwarden
2. Конфигурация вне репозитория (`~/.cursor/mcp.json`)
3. Автоматические резервные копии при каждом изменении
4. Ротация токенов каждые 90 дней

### ❌ Что НЕ делать
- Не коммитьте токены в Git
- Не храните токены в `.env` файлах проекта
- Не делитесь скриншотами с токенами
- Не отправляйте токены в чатах

## 📖 Получение токенов

### Supabase
```
URL: https://supabase.com/dashboard/project/YOUR_ID/auth/advanced?showConnect=true&connectTab=mcp
Действие: Generate Token
```

### Vercel
```
URL: https://vercel.com/account/tokens
Действие: Create Token → Имя: "Cursor MCP"
```

### Browserbase
```
URL: https://www.browserbase.com/settings/api
Действие: Copy API Key
```

### Hugging Face
```
URL: https://huggingface.co/settings/tokens
Действие: New token → Права: Read/Write
```

### Notion
```
URL: https://www.notion.so/my-integrations
Действие: + New integration → Имя: "Cursor MCP"
⚠️ Не забудьте: Share нужные страницы с интеграцией!
```

### Figma
```
URL: https://www.figma.com/settings
Действие: Personal access tokens → Generate new token
```

## 🔄 Синхронизация токенов

Если вы обновили токены вручную в Bitwarden:

```bash
./scripts/sync_cursor_mcp_from_bitwarden.sh
```

## 🛠 Полезные команды

```bash
# Проверка статуса Bitwarden
bw status

# Разблокировка Bitwarden
export BW_SESSION=$(bw unlock --raw)

# Список всех записей MCP
bw list items --search "MCP Token"

# Синхронизация с сервером Bitwarden
bw sync

# Проверка конфигурации MCP
cat ~/.cursor/mcp.json | jq .
```

## 🆘 Устранение проблем

### Bitwarden заблокирован
```bash
export BW_SESSION=$(bw unlock --raw)
bw status
```

### MCP сервер не подключается
1. Проверьте логи: Cursor → Help → Toggle Developer Tools → Console
2. Фильтр в консоли: "MCP"
3. Проверьте токен в сервисе

### Восстановление конфигурации
```bash
# Посмотреть резервные копии
ls -la ~/.cursor/mcp.json.backup.*

# Восстановить из резервной копии
cp ~/.cursor/mcp.json.backup.TIMESTAMP ~/.cursor/mcp.json
```

## 📊 Статус интеграции

| Сервис | Статус | Тип | Документация |
|--------|--------|-----|--------------|
| Supabase | ✅ Готов | HTTP | [Supabase MCP](https://supabase.com/docs/guides/platform/mcp) |
| Vercel | ✅ Готов | HTTP | [Vercel API](https://vercel.com/docs/rest-api) |
| Browserbase | ✅ Готов | CLI | [Browserbase Docs](https://docs.browserbase.com/) |
| Hugging Face | ✅ Готов | CLI | [HF Docs](https://huggingface.co/docs) |
| Notion | ✅ Готов | CLI | [Notion API](https://developers.notion.com/) |
| Figma | ✅ Готов | HTTP | [Figma API](https://www.figma.com/developers/api) |
| GitKraken | ✅ Готов | CLI | Встроенный |

## 💡 Полезные советы

### Автоматизация в shell

Добавьте в `~/.zshrc` или `~/.bashrc`:

```bash
# Быстрая разблокировка Bitwarden
alias bwu='export BW_SESSION=$(bw unlock --raw)'

# Синхронизация MCP
alias mcp-sync='~/path/to/dropshipping-system/scripts/sync_cursor_mcp_from_bitwarden.sh'

# Настройка MCP
alias mcp-setup='~/path/to/dropshipping-system/scripts/setup_mcp_services.sh'
```

### Примеры использования в Cursor

**Работа с базой данных:**
```
"Покажи структуру таблицы users в Supabase"
"Создай миграцию для добавления поля avatar_url"
```

**Деплой на Vercel:**
```
"Задеплой текущий проект на Vercel production"
"Покажи логи последнего деплоя"
```

**Работа с Notion:**
```
"Найди все задачи со статусом 'In Progress' в Notion"
"Обнови документацию API в Notion"
```

**Получение дизайна из Figma:**
```
"Экспортируй цветовую палитру из Figma"
"Получи размеры компонента Button из дизайн-системы"
```

## 🔗 Дополнительные ресурсы

### Официальная документация
- [Cursor MCP Docs](https://cursor.com/docs/context/mcp)
- [MCP Install Links](https://cursor.com/docs/context/mcp/install-links)
- [Cursor Cookbook](https://cursor.com/docs/cookbook/web-development)
- [Troubleshooting](https://cursor.com/docs/troubleshooting)
- [Bitwarden CLI](https://bitwarden.com/help/cli/)

### Проектная документация
- [Быстрый старт](docs/MCP_QUICK_START.md)
- [Полная настройка](docs/CURSOR_MCP_SETUP.md)
- [Управление секретами](docs/SECRETS_MANAGEMENT.md)

## 🎓 Обучение

### Для начинающих
1. Прочитайте [MCP_QUICK_START.md](docs/MCP_QUICK_START.md)
2. Настройте Supabase (основной сервис)
3. Попробуйте простые команды в Cursor
4. Постепенно добавляйте другие сервисы

### Для продвинутых
1. Изучите [CURSOR_MCP_SETUP.md](docs/CURSOR_MCP_SETUP.md)
2. Настройте все сервисы через `setup_mcp_services.sh all`
3. Создайте алиасы в shell для быстрого доступа
4. Интегрируйте в CI/CD pipeline

## 📝 Чеклист настройки

- [ ] Установлен Bitwarden CLI
- [ ] Установлен jq
- [ ] Выполнен вход в Bitwarden (`bw login`)
- [ ] Разблокировано хранилище (`export BW_SESSION=...`)
- [ ] Запущен скрипт настройки для нужных сервисов
- [ ] Получены и сохранены токены
- [ ] Перезапущен Cursor IDE
- [ ] Проверена работа MCP серверов в Cursor
- [ ] Создан алиас для быстрой разблокировки Bitwarden
- [ ] Настроена синхронизация токенов

## 🤝 Поддержка

Если возникли проблемы:

1. **Проверьте документацию**: [docs/](docs/)
2. **Проверьте версии инструментов**:
   ```bash
   bw --version  # >= 2024.x.x
   jq --version  # >= 1.6
   ```
3. **Проверьте логи Cursor**: Developer Tools → Console → "MCP"
4. **Восстановите из резервной копии** и попробуйте снова

## 📈 Roadmap

- [x] Базовая настройка MCP с Bitwarden
- [x] Автоматизированные скрипты установки
- [x] Поддержка всех основных сервисов
- [ ] Автоматическая ротация токенов
- [ ] Web UI для управления токенами
- [ ] Интеграция с CI/CD
- [ ] Docker-контейнер для изолированной работы

## 📄 Лицензия

Этот проект является частью Dropshipping System.

---

**Время настройки**: 15-20 минут
**Сложность**: Легкая
**Требуется**: Bitwarden аккаунт, аккаунты в сервисах

🎉 **Наслаждайтесь безопасной и мощной интеграцией Cursor с вашими любимыми сервисами!**

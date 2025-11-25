# 🚀 Быстрая настройка Cursor MCP с Bitwarden

## Что делает эта настройка?

Подключает Cursor IDE к внешним сервисам через Model Context Protocol (MCP) с **безопасным хранением всех токенов в Bitwarden**.

## ⚡️ Быстрый старт (10 минут)

### 1. Установка Bitwarden CLI

```bash
brew install bitwarden-cli jq
```

### 2. Авторизация в Bitwarden

```bash
# Войдите (один раз)
bw login

# Разблокируйте хранилище
export BW_SESSION=$(bw unlock --raw)
```

💡 **Совет**: Добавьте в `~/.zshrc`:
```bash
alias bwu='export BW_SESSION=$(bw unlock --raw)'
```

### 3. Получение токенов через браузер

```bash
# Интерактивное меню
./scripts/get_tokens_via_browser.sh

# Или для конкретного сервиса
./scripts/get_tokens_via_browser.sh supabase
```

Скрипт откроет нужную страницу в Safari и покажет подробные инструкции.

### 4. Настройка MCP сервисов

```bash
# Интерактивное меню
./scripts/setup_mcp_services.sh

# Один сервис
./scripts/setup_mcp_services.sh supabase

# Все сервисы
./scripts/setup_mcp_services.sh all
```

### 5. Перезапуск Cursor

Полностью закройте и откройте Cursor IDE.

## 📋 Доступные сервисы

| Сервис | Что дает | Скрипт |
|--------|----------|--------|
| 🗄️ **Supabase** | Работа с БД, Auth, Storage | `supabase` |
| 🚀 **Vercel** | Деплой, логи, управление проектами | `vercel` |
| 🌐 **Browserbase** | Автоматизация браузера для тестов | `browserbase` |
| 🤖 **Hugging Face** | AI модели, датасеты | `huggingface` |
| 📝 **Notion** | Документация, задачи | `notion` |
| 🎨 **Figma** | Дизайн-системы, компоненты | `figma` |

## 📖 Документация

- **[README_MCP_SETUP.md](README_MCP_SETUP.md)** - Полное руководство
- **[docs/MCP_QUICK_START.md](docs/MCP_QUICK_START.md)** - Быстрый старт с примерами
- **[docs/CURSOR_MCP_SETUP.md](docs/CURSOR_MCP_SETUP.md)** - Детальная настройка
- **[docs/SECRETS_MANAGEMENT.md](docs/SECRETS_MANAGEMENT.md)** - Управление секретами

## 🔧 Скрипты

```bash
# Получение токенов через браузер (с автооткрытием Safari)
./scripts/get_tokens_via_browser.sh [service]

# Настройка MCP с сохранением в Bitwarden
./scripts/setup_mcp_services.sh [service]

# Настройка только Supabase (быстрая версия)
./scripts/setup_supabase_mcp.sh

# Синхронизация токенов из Bitwarden
./scripts/sync_cursor_mcp_from_bitwarden.sh
```

## 💡 Примеры использования в Cursor

После настройки используйте в чате Cursor:

### Supabase
```
"Покажи структуру таблицы orders"
"Создай миграцию для добавления поля status"
"Выполни SELECT * FROM users WHERE role = 'admin'"
```

### Vercel
```
"Задеплой на production"
"Покажи логи последнего деплоя"
"Откати деплой на предыдущую версию"
```

### Notion
```
"Найди все задачи со статусом TODO"
"Обнови раздел API Documentation"
"Создай новую страницу для Release Notes"
```

### Figma
```
"Экспортируй цвета из дизайн-системы"
"Получи размеры компонента Button"
"Покажи все иконки из библиотеки"
```

## 🔐 Безопасность

### ✅ Что делается правильно
- Токены хранятся только в Bitwarden
- Конфигурация вне репозитория (`~/.cursor/mcp.json`)
- Автоматические резервные копии
- Ротация токенов каждые 90 дней

### ❌ Что НЕ делать
- Не коммитьте токены в Git
- Не храните в `.env` файлах проекта
- Не делитесь скриншотами с токенами

## 🆘 Помощь

### Bitwarden заблокирован
```bash
export BW_SESSION=$(bw unlock --raw)
```

### MCP не подключается
1. Проверьте логи: Cursor → Help → Developer Tools → Console
2. Фильтр: "MCP"
3. Проверьте токен в сервисе

### Восстановление
```bash
# Резервные копии
ls ~/.cursor/mcp.json.backup.*

# Восстановить
cp ~/.cursor/mcp.json.backup.TIMESTAMP ~/.cursor/mcp.json
```

## 📚 Ссылки

- [Cursor MCP Docs](https://cursor.com/docs/context/mcp)
- [MCP Install Links](https://cursor.com/docs/context/mcp/install-links)
- [Cursor Cookbook](https://cursor.com/docs/cookbook/web-development)
- [Bitwarden CLI](https://bitwarden.com/help/cli/)

## ✨ Рекомендуемый порядок настройки

1. **Supabase** - основная база данных
2. **Vercel** - деплой и хостинг
3. **Notion** - документация
4. **Figma** - дизайн
5. **Browserbase** - тестирование
6. **Hugging Face** - AI функции

---

**Время настройки**: 2-3 минуты на сервис
**Сложность**: Легкая
**Требуется**: Bitwarden аккаунт, аккаунты в сервисах

🎉 **Готово! Теперь у вас безопасная интеграция Cursor со всеми сервисами!**

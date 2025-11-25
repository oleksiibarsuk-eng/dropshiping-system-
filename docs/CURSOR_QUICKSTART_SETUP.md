# 🚀 Настройка Cursor согласно Quickstart

Данная документация основана на [официальном Quickstart Cursor](https://cursor.com/docs/get-started/quickstart).

## 📋 Содержание

1. [Открытие проекта в Cursor](#открытие-проекта-в-cursor)
2. [Автодополнение с Tab](#автодополнение-с-tab)
3. [Inline Edit (Cmd+K)](#inline-edit-cmdk)
4. [Чат с Agent (Cmd+I)](#чат-с-agent-cmdi)
5. [Создание правил (Cursor Rules)](#создание-правил-cursor-rules)
6. [Настройка MCP серверов](#настройка-mcp-серверов)

## Открытие проекта в Cursor

### Вариант 1: Использование существующего проекта

1. Откройте Cursor
2. Откройте папку проекта:
   - Используйте `Cmd+O` (macOS) или `Ctrl+O` (Windows/Linux)
   - Или через командную строку:
   ```bash
   cursor "/Users/admin/Documents/drop new/dropshiping-system--2"
   ```

### Вариант 2: Клонирование примера проекта

Если хотите попробовать на примере:

```bash
git clone git@github.com:voxelize/voxelize.git && \
cd voxelize && \
cursor .
```

## Автодополнение с Tab

[Tab](https://cursor.com/docs/configuration/kbd#tab) - это модель автодополнения, обученная специально для Cursor.

### Возможности Tab:

- Автодополнение **нескольких строк и блоков** кода
- Переход **внутри** и **между** файлами к следующему предложению автодополнения

### Как использовать:

1. Начните вводить начало функции: `function calculate`
2. Предложения Tab появятся автоматически
3. Нажмите `Tab` для принятия предложения
4. Cursor предложит параметры и тело функции

### Пример:

```javascript
// Начните вводить:
function calculate

// Tab предложит:
function calculatePrice(cost, margin) {
  return cost * (1 + margin / 100);
}
```

## Inline Edit (Cmd+K)

Inline Edit позволяет быстро редактировать выделенный код.

### Как использовать:

1. Выделите функцию или блок кода
2. Нажмите `Cmd+K` (macOS) или `Ctrl+K` (Windows/Linux)
3. Введите инструкцию, например: "make this function calculate fibonacci numbers"
4. Нажмите `Return` для применения изменений
5. Cursor добавит импорты и документацию при необходимости

### Пример:

```javascript
// Выделите эту функцию:
function calculatePrice(cost, margin) {
  return cost * (1 + margin / 100);
}

// Нажмите Cmd+K и введите:
// "add validation for negative values and return error message"

// Cursor изменит на:
function calculatePrice(cost, margin) {
  if (cost < 0 || margin < 0) {
    throw new Error('Cost and margin must be positive numbers');
  }
  return cost * (1 + margin / 100);
}
```

## Чат с Agent (Cmd+I)

[Agent](https://cursor.com/docs/agent/overview) - это мощный инструмент для выполнения сложных задач.

### Как использовать:

1. Откройте панель Chat: `Cmd+I` (macOS) или `Ctrl+I` (Windows/Linux)
2. Задайте вопрос или попросите выполнить задачу
3. Agent выполнит задачу, создаст файлы, запустит тесты и т.д.

### Примеры запросов:

- "Add tests for this function and run them"
- "Refactor this code to use async/await"
- "Create a new API endpoint for product search"
- "Fix all TypeScript errors in this file"

### Пример работы:

```
Вы: Add tests for calculatePrice function and run them

Agent:
✅ Создан файл: tests/calculatePrice.test.js
✅ Написаны тесты:
  - Тест для положительных значений
  - Тест для отрицательных значений (ошибка)
  - Тест для нулевых значений
✅ Запущены тесты: 3 passed, 0 failed
```

## Создание правил (Cursor Rules)

Cursor Rules позволяют настроить поведение AI под ваш проект.

### Как создать правило:

1. Откройте Command Palette: `Cmd+Shift+P` (macOS) или `Ctrl+Shift+P` (Windows/Linux)
2. Найдите: "New Cursor Rule"
3. Назовите правило (например: `style-guide`)
4. Выберите тип правила: "Always" (применяется всегда)
5. Определите стиль:

```
Prefer using camelCase for variable names
Use Russian for comments and documentation
Always add error handling for API calls
```

### Существующие правила в проекте:

Проект уже содержит несколько правил в `.cursor/rules/`:

- `project-standards.mdc` - общие стандарты проекта (всегда применяется)
- `style-guide.mdc` - стиль кода и соглашения
- `api-integrations.mdc` - стандарты API интеграций
- `documentation.mdc` - правила документирования
- `n8n-workflows.mdc` - правила n8n workflows
- `ai-agents.mdc` - правила работы с AI агентами
- `database.mdc` - правила работы с базой данных

### Просмотр правил:

```bash
# Список всех правил
ls -la .cursor/rules/

# Просмотр конкретного правила
cat .cursor/rules/style-guide.mdc
```

## Настройка MCP серверов

MCP (Model Context Protocol) серверы расширяют возможности Cursor.

### Вариант 1: Через MCP Directory

1. Посетите [MCP Directory](https://cursor.com/docs/context/mcp/directory)
2. Выберите инструмент
3. Нажмите "Install"

### Вариант 2: Ручная установка

1. Откройте Cursor Settings: `Cmd+Shift+J` (macOS) или `Ctrl+Shift+J` (Windows/Linux)
2. Перейдите в "Tools & Integrations"
3. Нажмите "New MCP Server"
4. Добавьте конфигурацию

### Настроенные MCP серверы в проекте

Проект уже настроен с MCP Browser Extension:

**Конфигурация**: `~/.cursor/mcp.json`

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

### Проверка MCP серверов:

```bash
# Проверить конфигурацию
cat ~/.cursor/mcp.json

# Перезапустить Cursor для применения изменений
# (полностью закройте и откройте снова)
```

### Документация по MCP:

- [SETUP_MCP_BROWSER.md](SETUP_MCP_BROWSER.md) - Настройка браузерного расширения
- [Cursor MCP Documentation](https://cursor.com/docs/context/mcp) - Официальная документация

## Дополнительные возможности

### Горячие клавиши

- `Tab` - Принять автодополнение
- `Cmd+K` / `Ctrl+K` - Inline Edit
- `Cmd+I` / `Ctrl+I` - Открыть Chat с Agent
- `Cmd+Shift+P` / `Ctrl+Shift+P` - Command Palette
- `Cmd+Shift+J` / `Ctrl+Shift+J` - Settings

### Темы

Настройте тему Cursor:
1. Settings → Appearance → Theme
2. Выберите тему (Light/Dark/High Contrast)

### Shell Commands

Настройте команды терминала:
1. Settings → Shell Commands
2. Добавьте кастомные команды

## Следующие шаги

Рекомендуем пройти [AI Foundations курс](https://cursor.com/learn) для изучения:

- Выбор моделей
- Управление контекстом
- Эффективное использование агентов

## Полезные ссылки

- [Cursor Quickstart](https://cursor.com/docs/get-started/quickstart) - Официальный Quickstart
- [Keyboard Shortcuts](https://cursor.com/docs/configuration/kbd) - Горячие клавиши
- [Themes](https://cursor.com/docs/configuration/themes) - Темы оформления
- [Shell Commands](https://cursor.com/docs/configuration/shell) - Команды терминала
- [Agent Overview](https://cursor.com/docs/agent/overview) - Документация по Agent
- [MCP Directory](https://cursor.com/docs/context/mcp/directory) - Каталог MCP серверов

## См. также

- [CURSOR_AI_INTEGRATION.md](CURSOR_AI_INTEGRATION.md) - Полная документация по интеграции Cursor AI
- [SETUP_MCP_BROWSER.md](SETUP_MCP_BROWSER.md) - Настройка MCP браузерного расширения
- [SETUP_CODEX.md](SETUP_CODEX.md) - Настройка Codex в Cursor


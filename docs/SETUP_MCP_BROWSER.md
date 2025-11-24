# 🌐 Настройка MCP браузерного расширения для Cursor

## Обзор

MCP (Model Context Protocol) браузерное расширение позволяет Cursor AI автоматически управлять браузером Chrome для получения ключей и автоматизации задач.

## Предварительные требования

1. **Node.js** установлен (проверьте: `node --version`)
2. **Cursor IDE** установлен и запущен
3. **Chrome браузер** установлен

## Шаг 1: Настройка MCP конфигурации

MCP конфигурация находится в файле `~/.cursor/mcp.json`.

### Автоматическая настройка

```bash
# Создайте правильную конфигурацию
cat > ~/.cursor/mcp.json << 'EOF'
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
EOF
```

### Ручная настройка

1. Откройте файл `~/.cursor/mcp.json` в редакторе
2. Убедитесь, что конфигурация выглядит так:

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

## Шаг 2: Перезапуск Cursor

После изменения конфигурации MCP:

1. **Полностью закройте Cursor** (Cmd+Q на macOS)
2. **Запустите Cursor снова**
3. MCP сервер должен автоматически запуститься при старте

## Шаг 3: Проверка работы

### Проверка через терминал

```bash
# Проверьте, что конфигурация правильная
cat ~/.cursor/mcp.json

# Проверьте, что npx доступен
which npx
npx --version
```

### Проверка в Cursor

1. Откройте Cursor
2. Попробуйте использовать команды браузера через AI
3. Если MCP настроен правильно, вы сможете использовать:
   - `browser_navigate` - навигация по страницам
   - `browser_snapshot` - получение снимка страницы
   - `browser_click` - клики по элементам
   - `browser_type` - ввод текста
   - И другие команды браузера

## Шаг 4: Использование для получения ключей Shopify

После настройки MCP вы можете использовать автоматизацию:

```bash
# Запустите скрипт, который использует MCP
./scripts/get_shopify_keys_mcp.sh
```

Или используйте напрямую через Cursor AI:
- "Открой Chrome и перейди на admin.shopify.com"
- "Получи ключи Shopify автоматически"

## Устранение проблем

### Ошибка: "Failed to launch chromium"

**Причина:** MCP сервер не может найти Chrome или Chromium

**Решение:**
1. Убедитесь, что Chrome установлен:
   ```bash
   ls -la "/Applications/Google Chrome.app"
   ```

2. Проверьте путь к Chrome в системе

3. Перезапустите Cursor

### Ошибка: "MCP server not found"

**Причина:** MCP сервер не запустился

**Решение:**
1. Проверьте конфигурацию `~/.cursor/mcp.json`
2. Убедитесь, что Node.js установлен
3. Попробуйте запустить вручную:
   ```bash
   npx -y @agentdeskai/browser-tools-mcp@1.2.0
   ```

### MCP не работает после настройки

**Решение:**
1. Полностью закройте Cursor (Cmd+Q)
2. Удалите кэш MCP (если есть):
   ```bash
   rm -rf ~/.cursor/mcp-cache
   ```
3. Запустите Cursor снова

## Альтернативные методы

Если MCP браузер не работает, используйте:

1. **Python + Selenium** (уже настроен):
   ```bash
   python3 scripts/get_shopify_keys_auto.py
   ```

2. **Системные команды**:
   ```bash
   ./scripts/get_shopify_keys.sh
   ```

## Дополнительная информация

- [MCP Documentation](https://modelcontextprotocol.io/)
- [Browser Tools MCP](https://github.com/agentdeskai/browser-tools-mcp)
- [Cursor MCP Setup](https://cursor.sh/docs/mcp)

## См. также

- [SETUP_SHOPIFY_BROWSER.md](SETUP_SHOPIFY_BROWSER.md) - Автоматизация Shopify через браузер
- [SECRETS_MANAGEMENT.md](SECRETS_MANAGEMENT.md) - Управление секретами



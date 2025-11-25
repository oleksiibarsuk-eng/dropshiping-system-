# ☁️ Настройка Cursor Cloud, Browser Extension и Privacy Mode

## Обзор

Данная документация описывает настройку:

1. **Cursor Cloud** - облачная платформа для синхронизации и совместной работы
2. **Cursor Browser Extension** - расширение браузера для интеграции с Cursor
3. **Privacy Mode** - режим конфиденциальности для защиты данных

## 1. Настройка Cursor Cloud

Cursor Cloud предоставляет:

- Синхронизацию настроек между устройствами
- Облачное хранение проектов
- Совместную работу над кодом
- Резервное копирование

### Шаг 1: Регистрация в Cursor Cloud

1. Откройте Cursor
2. Нажмите `Cmd+Shift+P` (macOS) или `Ctrl+Shift+P` (Windows/Linux)
3. Найдите команду: **"Cursor: Sign In"** или **"Cursor: Sign Up"**
4. Следуйте инструкциям для создания аккаунта или входа

### Шаг 2: Настройка синхронизации

1. Откройте Settings: `Cmd+,` (macOS) или `Ctrl+,` (Windows/Linux)
2. Перейдите в раздел **"Sync"** или **"Account"**
3. Включите синхронизацию:
   - Settings (настройки)
   - Extensions (расширения)
   - Keybindings (горячие клавиши)
   - Snippets (сниппеты)

### Шаг 3: Проверка подключения

```bash
# Проверьте статус синхронизации в Cursor
# Settings → Account → Sync Status
```

### Настройка через командную строку

```bash
# Войти в Cursor Cloud через CLI (если доступно)
cursor --sign-in

# Проверить статус
cursor --status
```

## 2. Установка Cursor Browser Extension

Browser Extension позволяет:

- Интегрировать Cursor с браузером
- Использовать AI функции в браузере
- Синхронизировать закладки и настройки

### Для Google Chrome

1. Откройте [Chrome Web Store - Cursor Extension](https://chromewebstore.google.com/detail/cursor-extension/ahgegdapchdililmnapdklnlnhdjngaj)
2. Нажмите **"Add to Chrome"**
3. Подтвердите установку
4. Иконка Cursor появится в панели инструментов

### Для Mozilla Firefox

1. Откройте [Firefox Add-ons - Cursor Plus](https://addons.mozilla.org/en-US/firefox/addon/cursor-plus/)
2. Нажмите **"Add to Firefox"**
3. Подтвердите установку

### Для Microsoft Edge

1. Откройте [Edge Add-ons](https://microsoftedge.microsoft.com/addons)
2. Найдите "Cursor Extension"
3. Нажмите **"Get"** для установки

### Настройка расширения

После установки:

1. Нажмите на иконку Cursor в панели инструментов браузера
2. Войдите в свой аккаунт Cursor
3. Настройте параметры:
   - Включить AI автодополнение
   - Синхронизация закладок
   - Интеграция с GitHub/GitLab

### Проверка работы расширения

```bash
# Откройте консоль браузера (F12)
# Проверьте, что расширение загружено
# В консоли должно быть: "Cursor Extension loaded"
```

## 3. Настройка Privacy Mode

Privacy Mode защищает ваши данные и ограничивает сбор информации.

### В редакторе Cursor

#### Шаг 1: Открыть настройки Privacy

1. Откройте Cursor
2. Нажмите `Cmd+,` (macOS) или `Ctrl+,` (Windows/Linux)
3. Перейдите в раздел **"Privacy"** или **"Конфиденциальность"**

#### Шаг 2: Включить Privacy Mode

Включите следующие опции:

- **Disable Telemetry** - Отключить телеметрию
- **Disable Error Reporting** - Отключить отправку отчетов об ошибках
- **Local Mode Only** - Использовать только локальные модели
- **Disable Cloud Sync** - Отключить облачную синхронизацию (опционально)
- **Disable Usage Analytics** - Отключить аналитику использования

#### Шаг 3: Настройка через settings.json

Откройте файл настроек:

```bash
# macOS
open ~/Library/Application\ Support/Cursor/User/settings.json

# Linux
open ~/.config/Cursor/User/settings.json

# Windows
%APPDATA%\Cursor\User\settings.json
```

Добавьте следующие настройки:

```json
{
  "cursor.privacy.telemetry": false,
  "cursor.privacy.errorReporting": false,
  "cursor.privacy.usageAnalytics": false,
  "cursor.privacy.localMode": true,
  "cursor.privacy.disableCloudSync": false,
  "cursor.privacy.dataCollection": "minimal"
}
```

### В Browser Extension

1. Нажмите на иконку Cursor в браузере
2. Откройте настройки расширения
3. Включите:
   - **Privacy Mode** - Режим конфиденциальности
   - **Disable Tracking** - Отключить отслеживание
   - **Local Processing** - Локальная обработка данных

### Дополнительные настройки конфиденциальности

#### Ограничение отправки данных

```json
{
  "cursor.privacy.sendCrashReports": false,
  "cursor.privacy.sendUsageData": false,
  "cursor.privacy.sendErrorReports": false,
  "cursor.privacy.allowAnonymousUsage": false
}
```

#### Локальное хранение

```json
{
  "cursor.privacy.localStorage": true,
  "cursor.privacy.disableRemoteStorage": true,
  "cursor.privacy.encryptLocalData": true
}
```

## 4. Автоматическая настройка

Используйте скрипт для автоматической настройки:

```bash
./scripts/setup_cursor_cloud.sh
```

Скрипт выполнит:

- Проверку установки Cursor
- Настройку Privacy Mode
- Проверку Browser Extension
- Создание конфигурационных файлов

## 5. Проверка настроек

### Проверка Cursor Cloud

```bash
# В Cursor: Settings → Account
# Должен быть статус: "Signed in" или "Synced"
```

### Проверка Browser Extension

1. Откройте браузер
2. Проверьте наличие иконки Cursor в панели инструментов
3. Нажмите на иконку - должно открыться меню расширения

### Проверка Privacy Mode

```bash
# Проверьте настройки в settings.json
cat ~/Library/Application\ Support/Cursor/User/settings.json | grep privacy

# Должны быть установлены:
# "cursor.privacy.telemetry": false
# "cursor.privacy.errorReporting": false
```

## 6. Устранение проблем

### Cursor Cloud не подключается

**Решение:**

1. Проверьте интернет-соединение
2. Проверьте файрвол и прокси-настройки
3. Попробуйте выйти и войти снова

### Browser Extension не работает

**Решение:**

1. Перезагрузите браузер
2. Проверьте, что расширение включено
3. Удалите и установите расширение заново

### Privacy Mode не применяется

**Решение:**

1. Перезапустите Cursor после изменения настроек
2. Проверьте, что settings.json сохранен корректно
3. Убедитесь, что нет конфликтующих настроек

## 7. Рекомендации по безопасности

1. **Всегда используйте Privacy Mode** для работы с конфиденциальными данными
2. **Регулярно обновляйте Cursor** для получения исправлений безопасности
3. **Используйте двухфакторную аутентификацию** для Cursor Cloud
4. **Проверяйте разрешения** Browser Extension
5. **Ограничивайте доступ** к облачной синхронизации для чувствительных проектов

## См. также

- [SETUP_CURSOR_CLOUD_AGENTS_API.md](SETUP_CURSOR_CLOUD_AGENTS_API.md) - Настройка Cloud Agents API
- [CURSOR_QUICKSTART_SETUP.md](CURSOR_QUICKSTART_SETUP.md) - Быстрый старт с Cursor
- [CURSOR_AI_INTEGRATION.md](CURSOR_AI_INTEGRATION.md) - Интеграция Cursor AI
- [SETUP_MCP_BROWSER.md](SETUP_MCP_BROWSER.md) - Настройка MCP браузера
- [SECRETS_MANAGEMENT.md](SECRETS_MANAGEMENT.md) - Управление секретами

## Полезные ссылки

- [Cursor Official Website](https://cursor.sh/)
- [Cursor Documentation](https://docs.cursor.com/)
- [Cursor Privacy Policy](https://cursor.sh/privacy)
- [Chrome Web Store - Cursor Extension](https://chromewebstore.google.com/detail/cursor-extension/ahgegdapchdililmnapdklnlnhdjngaj)

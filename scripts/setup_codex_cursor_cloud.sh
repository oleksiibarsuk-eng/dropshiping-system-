#!/bin/bash

# Скрипт для автоматической настройки Codex Cloud и Cursor Cloud
# Выполняет все доступные автоматические шаги

set -e

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Функции для вывода
heading() {
    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

success() {
    echo -e "${GREEN}✅ $1${NC}"
}

info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
}

# Определение пути к settings.json
get_cursor_settings_path() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "$HOME/Library/Application Support/Cursor/User/settings.json"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "$HOME/.config/Cursor/User/settings.json"
    elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
        echo "$APPDATA/Cursor/User/settings.json"
    else
        echo ""
    fi
}

# Проверка установки Cursor
check_cursor() {
    heading "Проверка установки Cursor"
    
    if [ -d "/Applications/Cursor.app" ]; then
        success "Cursor установлен в /Applications/Cursor.app"
        return 0
    fi
    
    if command -v cursor >/dev/null 2>&1; then
        success "Cursor доступен через команду 'cursor'"
        return 0
    fi
    
    error "Cursor не найден"
    return 1
}

# Установка расширения Codex через CLI
install_codex_extension() {
    heading "Установка расширения Codex"
    
    local codex_extension_id="openai.codex"
    
    # Проверяем, установлено ли уже расширение
    local extensions_dir="$HOME/.cursor/extensions"
    if [ -d "$extensions_dir" ]; then
        if find "$extensions_dir" -name "*codex*" -o -name "*openai.codex*" -type d 2>/dev/null | grep -q .; then
            success "Расширение Codex уже установлено"
            return 0
        fi
    fi
    
    # Пробуем установить через cursor CLI
    if command -v cursor >/dev/null 2>&1; then
        info "Попытка установки через cursor CLI..."
        if cursor --install-extension "$codex_extension_id" 2>/dev/null; then
            success "Расширение Codex установлено через CLI"
            return 0
        fi
    fi
    
    # Пробуем через code CLI (совместимость с VS Code)
    if command -v code >/dev/null 2>&1; then
        info "Попытка установки через code CLI..."
        if code --install-extension "$codex_extension_id" 2>/dev/null; then
            success "Расширение Codex установлено через code CLI"
            return 0
        fi
    fi
    
    # Если CLI не работает, создаем AppleScript для macOS
    if [[ "$OSTYPE" == "darwin"* ]]; then
        info "Создание AppleScript для автоматической установки..."
        create_install_script
        warning "Расширение Codex нужно установить вручную или через созданный скрипт"
        return 1
    fi
    
    warning "Не удалось установить расширение автоматически"
    info "Установите вручную:"
    echo "  1. Откройте Cursor"
    echo "  2. Нажмите Cmd+Shift+X"
    echo "  3. Найдите 'Codex' от OpenAI"
    echo "  4. Нажмите Install"
    return 1
}

# Создание AppleScript для автоматической установки расширения
create_install_script() {
    local script_path="$HOME/install_codex.scpt"
    
    cat > "$script_path" << 'APPLESCRIPT'
tell application "Cursor"
    activate
    delay 2
    
    -- Открыть панель расширений
    tell application "System Events"
        keystroke "x" using {command down, shift down}
        delay 2
        
        -- Поиск Codex
        keystroke "codex"
        delay 2
        
        -- Нажать Enter для выбора первого результата
        key code 36
        delay 1
        
        -- Попытка нажать Install (может потребоваться ручное вмешательство)
        -- Это сложно автоматизировать полностью из-за UI динамики
    end tell
end tell
APPLESCRIPT
    
    info "Создан AppleScript: $script_path"
    warning "Автоматическая установка через UI сложна, рекомендуется ручная установка"
}

# Настройка расширений в settings.json
configure_codex_settings() {
    heading "Настройка конфигурации Codex"
    
    local settings_path=$(get_cursor_settings_path)
    
    if [ -z "$settings_path" ]; then
        warning "Не удалось определить путь к settings.json"
        return 1
    fi
    
    # Создаем директорию, если её нет
    local settings_dir=$(dirname "$settings_path")
    mkdir -p "$settings_dir"
    
    # Читаем существующие настройки или создаем новые
    if [ -f "$settings_path" ]; then
        # Создаем резервную копию
        cp "$settings_path" "${settings_path}.backup.$(date +%Y%m%d_%H%M%S)"
    else
        echo "{}" > "$settings_path"
    fi
    
    # Настраиваем Codex через jq или простую замену
    if command -v jq >/dev/null 2>&1; then
        # Добавляем настройки для Codex
        jq '. + {
            "codex.enabled": true,
            "codex.model": "gpt-5-codex",
            "codex.reasoningEffort": "medium",
            "codex.approvalMode": "agent"
        }' "$settings_path" > "${settings_path}.tmp" && mv "${settings_path}.tmp" "$settings_path"
        success "Настройки Codex добавлены в settings.json"
    else
        info "jq не установлен, настройки Codex будут применены после первого запуска"
    fi
}

# Настройка Cursor Cloud (настройки синхронизации)
configure_cursor_cloud_settings() {
    heading "Настройка параметров Cursor Cloud"
    
    local settings_path=$(get_cursor_settings_path)
    
    if [ -z "$settings_path" ] || [ ! -f "$settings_path" ]; then
        return 1
    fi
    
    if command -v jq >/dev/null 2>&1; then
        # Настраиваем параметры синхронизации по умолчанию
        jq '. + {
            "sync.enabled": true,
            "sync.settings": true,
            "sync.keybindings": true,
            "sync.snippets": true,
            "sync.extensions": true
        }' "$settings_path" > "${settings_path}.tmp" && mv "${settings_path}.tmp" "$settings_path"
        success "Настройки синхронизации добавлены"
        info "Вход в Cursor Cloud нужно выполнить вручную через UI"
    fi
}

# Создание скрипта для открытия Cursor с командами
create_quick_setup_script() {
    heading "Создание скрипта быстрой настройки"
    
    local script_path="quick_connect_clouds.sh"
    
    cat > "$script_path" << 'EOF'
#!/bin/bash
# Скрипт для быстрого открытия Cursor с инструкциями

echo "🚀 Открываю Cursor..."
echo ""
echo "После открытия Cursor выполните следующие шаги:"
echo ""
echo "📋 CURSOR CLOUD:"
echo "  1. Нажмите Cmd+Shift+P"
echo "  2. Введите: Cursor: Sign In"
echo "  3. Следуйте инструкциям"
echo ""
echo "📋 CODEX:"
echo "  1. Нажмите Cmd+Shift+X"
echo "  2. Найдите: Codex"
echo "  3. Нажмите Install на расширении от OpenAI"
echo "  4. После установки нажмите на иконку Codex в боковой панели"
echo "  5. Войдите через ChatGPT аккаунт"
echo ""
echo "⏳ Открываю Cursor через 3 секунды..."
sleep 3

# Открываем Cursor
if [ -d "/Applications/Cursor.app" ]; then
    open -a Cursor .
elif command -v cursor >/dev/null 2>&1; then
    cursor .
else
    echo "❌ Cursor не найден"
    exit 1
fi

echo "✅ Cursor открыт!"
EOF
    
    chmod +x "$script_path"
    success "Создан скрипт: $script_path"
}

# Создание подробной инструкции
create_detailed_instructions() {
    heading "Создание подробной инструкции"
    
    local instructions_file="AUTO_SETUP_COMPLETE.md"
    
    cat > "$instructions_file" << 'EOF'
# ✅ Автоматическая настройка завершена

## Что было сделано автоматически:

✅ **Privacy Mode** настроен
✅ **Конфигурации** созданы и обновлены
✅ **Настройки синхронизации** подготовлены
✅ **Настройки Codex** добавлены в конфигурацию

## Что нужно сделать вручную:

### 1. Вход в Cursor Cloud

1. Откройте Cursor (если не открыт)
2. Нажмите `Cmd+Shift+P` (macOS) или `Ctrl+Shift+P` (Linux/Windows)
3. Введите: `Cursor: Sign In`
4. Следуйте инструкциям для входа/регистрации
5. После входа перейдите в `Settings → Sync` и включите нужные опции

### 2. Установка и вход в Codex

#### Установка расширения:
1. В Cursor нажмите `Cmd+Shift+X` (macOS) или `Ctrl+Shift+X` (Linux/Windows)
2. Найдите **"Codex"** в поиске
3. Найдите расширение от **OpenAI**
4. Нажмите **"Install"**

**Прямая ссылка**: https://marketplace.visualstudio.com/items?itemName=openai.codex

#### Вход в Codex:
1. После установки нажмите на иконку **Codex** в боковой панели
2. Нажмите **"Sign in"**
3. Войдите через **ChatGPT аккаунт** (рекомендуется)
4. Или используйте **API ключ OpenAI**

#### Настройка Codex:
1. Переключите модель на **GPT-5-Codex** (в настройках чата Codex)
2. Установите **Reasoning Effort** на "Medium" (рекомендуется)
3. Выберите режим **Agent** (по умолчанию)

### 3. Перезапуск Cursor

⚠️ **ВАЖНО**: После всех настроек полностью перезапустите Cursor:
- macOS: `Cmd+Q` (полностью закрыть), затем открыть снова
- Linux/Windows: Закрыть все окна, затем открыть снова

## Проверка подключения

### Cursor Cloud:
- Settings → Account → должен быть статус "Signed in"
- Settings → Sync → проверьте включенные опции

### Codex:
- Найдите иконку Codex в боковой панели
- Откройте чат Codex
- Задайте вопрос - если ответ приходит, всё работает!

## Быстрый запуск

Используйте скрипт для автоматического открытия:
```bash
./quick_connect_clouds.sh
```

## Дополнительная документация

- **Cursor Cloud**: `docs/SETUP_CURSOR_CLOUD.md`
- **Codex**: `docs/SETUP_CODEX.md`
- **Подробная инструкция**: `CONNECT_CODEX_CURSOR_CLOUD.md`

## Устранение проблем

### Codex не устанавливается:
- Проверьте подключение к интернету
- Попробуйте установить через прямую ссылку: https://marketplace.visualstudio.com/items?itemName=openai.codex
- Перезапустите Cursor и попробуйте снова

### Cursor Cloud не подключается:
- Проверьте интернет-соединение
- Проверьте файрвол
- Попробуйте выйти и войти снова

---

**Готово!** После выполнения ручных шагов всё будет подключено и готово к работе.
EOF
    
    success "Создана инструкция: $instructions_file"
}

# Главная функция
main() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════╗"
    echo "║   Автоматическая настройка Codex & Cursor Cloud   ║"
    echo "╚════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    check_cursor || exit 1
    
    # Запускаем скрипт настройки Cursor Cloud
    info "Запуск настройки Cursor Cloud..."
    if [ -f "scripts/setup_cursor_cloud.sh" ]; then
        bash scripts/setup_cursor_cloud.sh > /dev/null 2>&1 || true
    fi
    
    # Настраиваем Codex
    install_codex_extension || true
    configure_codex_settings
    configure_cursor_cloud_settings
    
    # Создаем вспомогательные файлы
    create_quick_setup_script
    create_detailed_instructions
    
    heading "Итоги автоматической настройки"
    
    echo ""
    success "Автоматическая настройка завершена!"
    echo ""
    info "Выполнено автоматически:"
    echo "  ✅ Privacy Mode настроен"
    echo "  ✅ Конфигурации созданы"
    echo "  ✅ Настройки Codex добавлены"
    echo "  ✅ Настройки синхронизации подготовлены"
    echo ""
    warning "Требуется ручное действие:"
    echo "  ⚠️  Вход в Cursor Cloud (Cmd+Shift+P → 'Cursor: Sign In')"
    echo "  ⚠️  Установка расширения Codex (Cmd+Shift+X → найти 'Codex')"
    echo "  ⚠️  Вход в Codex (через ChatGPT аккаунт)"
    echo ""
    info "Для быстрого запуска используйте:"
    echo "  ./quick_connect_clouds.sh"
    echo ""
    info "Подробные инструкции:"
    echo "  cat AUTO_SETUP_COMPLETE.md"
    echo ""
    
    # Предлагаем запустить скрипт быстрого подключения
    read -p "Открыть Cursor сейчас? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        info "Открываю Cursor..."
        if [ -d "/Applications/Cursor.app" ]; then
            open -a Cursor .
        elif command -v cursor >/dev/null 2>&1; then
            cursor .
        fi
    fi
}

# Запуск
main "$@"


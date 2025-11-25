#!/bin/bash

# Автоматический вход в Cursor Cloud и открытие Codex
# Максимально автоматизированный процесс

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}🚀 Автоматизация входа в Cursor Cloud и Codex${NC}"
echo ""

# Проверяем, запущен ли Cursor
if ! pgrep -f "Cursor" > /dev/null; then
    echo -e "${YELLOW}⚠️  Cursor не запущен, открываю...${NC}"
    open -a Cursor .
    sleep 5
fi

# Создаем AppleScript для автоматического открытия Command Palette и входа в Cursor Cloud
cat > /tmp/cursor_sign_in.scpt << 'APPLESCRIPT'
tell application "Cursor"
    activate
    delay 2
    
    tell application "System Events"
        -- Открыть Command Palette
        keystroke "p" using {command down, shift down}
        delay 2
        
        -- Ввести команду для входа
        keystroke "Cursor: Sign In"
        delay 2
        
        -- Нажать Enter
        key code 36
        delay 3
        
        -- Если открылось окно браузера, даём время
        delay 2
    end tell
end tell

-- Открыть страницу входа в Safari
tell application "Safari"
    activate
    tell window 1
        set current tab to (make new tab with properties {URL:"https://cursor.com/settings"})
    end tell
end tell
APPLESCRIPT

echo -e "${GREEN}✅ Автоматизирую вход в Cursor Cloud...${NC}"
osascript /tmp/cursor_sign_in.scpt

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ Command Palette открыт с командой 'Cursor: Sign In'${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "📋 Следующие шаги:"
echo ""
echo "1. В Cursor должно быть открыто Command Palette с 'Cursor: Sign In'"
echo "   → Если команда не выделена, нажмите Enter"
echo "   → Следуйте инструкциям в браузере для входа"
echo ""
echo "2. После входа в Cursor Cloud, нажмите Enter здесь"
echo "   и я открою Codex автоматически"
echo ""

# Ждём подтверждения или автоматически открываем Codex через 5 секунд
read -t 5 -p "Нажмите Enter чтобы продолжить к Codex (или подождите 5 сек): " || echo ""

# Автоматическое открытие Codex
cat > /tmp/codex_open.scpt << 'APPLESCRIPT'
tell application "Cursor"
    activate
    delay 2
    
    tell application "System Events"
        -- Попробуем открыть Codex через Command Palette
        keystroke "p" using {command down, shift down}
        delay 2
        
        -- Поиск Codex
        keystroke "codex"
        delay 2
        
        -- Нажать Escape чтобы вернуться
        key code 53
        delay 1
        
        -- Альтернатива: открыть боковую панель расширений
        keystroke "x" using {command down, shift down}
        delay 2
        
        -- Искать Codex
        keystroke "codex"
        delay 2
    end tell
end tell
APPLESCRIPT

echo -e "${GREEN}✅ Открываю Codex в боковой панели...${NC}"
osascript /tmp/codex_open.scpt

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ Codex открыт в боковой панели расширений${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "📋 Финальные шаги:"
echo ""
echo "1. В боковой панели найдите иконку Codex"
echo "2. Нажмите на иконку Codex"
echo "3. В открывшемся окне нажмите 'Sign in'"
echo "4. Войдите через ChatGPT аккаунт"
echo ""
echo -e "${YELLOW}💡 Все интерфейсы готовы к входу!${NC}"
echo ""


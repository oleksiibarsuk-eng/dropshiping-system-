-- AppleScript для автоматизации входа в Cursor Cloud и Codex
-- Запуск: osascript scripts/automate_cursor_setup.scpt

tell application "Cursor"
    activate
    delay 2
    
    tell application "System Events"
        -- Открыть Command Palette
        keystroke "p" using {command down, shift down}
        delay 2
        
        -- Ввести команду для входа в Cursor Cloud
        keystroke "Cursor: Sign In"
        delay 1
        key code 36 -- Enter
        delay 3
        
        -- Вернуться обратно (Esc)
        key code 53 -- Escape
        delay 1
    end tell
end tell

-- Сообщение о необходимости ручного входа
display dialog "Откройте браузер для входа в Cursor Cloud, затем нажмите OK" buttons {"OK"} default button 1

tell application "Cursor"
    activate
    delay 1
    
    tell application "System Events"
        -- Открыть Extensions для установки Codex
        keystroke "x" using {command down, shift down}
        delay 2
        
        -- Поиск Codex
        keystroke "codex"
        delay 2
        
        -- Нажать Enter для поиска
        key code 36 -- Enter
        delay 2
    end tell
end tell


#!/usr/bin/env bash
set -euo pipefail

# Скрипт для открытия документов в браузере/редакторе
# Использование: ./scripts/open_docs.sh <doc_path> [--browser|--editor]

# Цвета
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Парсинг аргументов
DOC_PATH="${1:-}"
MODE="${2:-auto}"

if [ -z "$DOC_PATH" ]; then
    echo "Использование: $0 <doc_path> [--browser|--editor|--chrome]"
    echo ""
    echo "Примеры:"
    echo "  $0 docs/SETUP_SHOPIFY.md"
    echo "  $0 docs/SETUP_SHOPIFY.md --browser"
    echo "  $0 docs/SETUP_SHOPIFY.md --chrome"
    exit 1
fi

# Проверка существования файла
if [ ! -f "$DOC_PATH" ]; then
    print_warning "Документ не найден: $DOC_PATH"
    exit 1
fi

# Определение режима открытия
case "$MODE" in
    --browser|--chrome)
        # Открытие в браузере (Chrome если возможно)
        if command -v open >/dev/null 2>&1; then
            # macOS
            if [ "$MODE" = "--chrome" ] && [ -d "/Applications/Google Chrome.app" ]; then
                open -a "Google Chrome" "$DOC_PATH"
                print_success "Открыто в Chrome: $DOC_PATH"
            else
                open "$DOC_PATH"
                print_success "Открыто в браузере: $DOC_PATH"
            fi
        elif command -v xdg-open >/dev/null 2>&1; then
            # Linux
            if [ "$MODE" = "--chrome" ] && command -v google-chrome >/dev/null 2>&1; then
                google-chrome "$DOC_PATH" 2>/dev/null || xdg-open "$DOC_PATH"
            else
                xdg-open "$DOC_PATH"
            fi
            print_success "Открыто в браузере: $DOC_PATH"
        else
            print_warning "Не удалось открыть в браузере. Путь: $DOC_PATH"
        fi
        ;;
    --editor)
        # Открытие в редакторе
        if [ -n "${EDITOR:-}" ]; then
            $EDITOR "$DOC_PATH"
            print_success "Открыто в редакторе: $DOC_PATH"
        elif command -v code >/dev/null 2>&1; then
            code "$DOC_PATH"
            print_success "Открыто в VS Code: $DOC_PATH"
        elif command -v nano >/dev/null 2>&1; then
            nano "$DOC_PATH"
        else
            print_warning "Редактор не найден. Путь: $DOC_PATH"
        fi
        ;;
    auto|*)
        # Автоматический выбор
        if command -v open >/dev/null 2>&1; then
            open "$DOC_PATH"
            print_success "Открыто: $DOC_PATH"
        elif command -v xdg-open >/dev/null 2>&1; then
            xdg-open "$DOC_PATH"
            print_success "Открыто: $DOC_PATH"
        else
            print_info "Документ: $DOC_PATH"
            cat "$DOC_PATH" | head -20
        fi
        ;;
esac


#!/usr/bin/env bash
# Утилиты для работы с контрольными пунктами
# Использование: source scripts/checkpoint_utils.sh

# Цвета
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Функции для вывода
print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Сохранение контрольного пункта
save_checkpoint() {
    local name="$1"
    local status="$2"
    local file="${3:-setup_checkpoints.json}"
    local details="${4:-}"
    
    if [ ! -f "$file" ]; then
        echo "{}" > "$file"
    fi
    
    if command -v jq >/dev/null 2>&1; then
        local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        jq --arg name "$name" \
           --arg status "$status" \
           --arg timestamp "$timestamp" \
           --arg details "$details" \
           '. + {($name): {status: $status, timestamp: $timestamp, details: $details}}' \
           "$file" > "${file}.tmp" && mv "${file}.tmp" "$file"
    else
        # Простое сохранение без jq
        local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        echo "{\"$name\": {\"status\": \"$status\", \"timestamp\": \"$timestamp\", \"details\": \"$details\"}}" >> "${file}.log"
    fi
}

# Загрузка статуса контрольного пункта
load_checkpoint() {
    local name="$1"
    local file="${2:-setup_checkpoints.json}"
    
    if [ ! -f "$file" ]; then
        return 1
    fi
    
    if command -v jq >/dev/null 2>&1; then
        jq -r ".[\"$name\"].status // empty" "$file" 2>/dev/null
    else
        grep -o "\"$name\".*\"status\":\"[^\"]*\"" "$file" 2>/dev/null | grep -o "\"status\":\"[^\"]*\"" | cut -d'"' -f4
    fi
}

# Проверка контрольного пункта
validate_checkpoint() {
    local name="$1"
    local validation_cmd="$2"
    local file="${3:-setup_checkpoints.json}"
    local max_attempts="${4:-3}"
    
    print_info "Контрольный пункт: $name"
    
    # Проверяем, не был ли уже пройден
    local existing_status=$(load_checkpoint "$name" "$file")
    if [ "$existing_status" = "passed" ]; then
        print_success "Контрольный пункт уже пройден: $name"
        return 0
    fi
    
    # Выполняем проверку с retry
    local attempt=1
    local delay=5
    
    while [ $attempt -le $max_attempts ]; do
        if eval "$validation_cmd" >/dev/null 2>&1; then
            save_checkpoint "$name" "passed" "$file" "Validation successful"
            print_success "Контрольный пункт пройден: $name"
            return 0
        else
            if [ $attempt -lt $max_attempts ]; then
                local wait_time=$((delay * attempt))
                print_warning "Попытка $attempt из $max_attempts не удалась. Повтор через ${wait_time}с..."
                sleep $wait_time
            fi
            attempt=$((attempt + 1))
        fi
    done
    
    save_checkpoint "$name" "failed" "$file" "Validation failed after $max_attempts attempts"
    print_error "Контрольный пункт не пройден: $name"
    return 1
}

# Список всех контрольных пунктов
list_checkpoints() {
    local file="${1:-setup_checkpoints.json}"
    
    if [ ! -f "$file" ]; then
        print_warning "Файл контрольных пунктов не найден: $file"
        return 1
    fi
    
    if command -v jq >/dev/null 2>&1; then
        jq -r 'to_entries[] | "\(.key): \(.value.status) (\(.value.timestamp))"' "$file"
    else
        cat "$file"
    fi
}

# Сброс контрольного пункта
reset_checkpoint() {
    local name="$1"
    local file="${2:-setup_checkpoints.json}"
    
    if [ ! -f "$file" ]; then
        return 1
    fi
    
    if command -v jq >/dev/null 2>&1; then
        jq "del(.[\"$name\"])" "$file" > "${file}.tmp" && mv "${file}.tmp" "$file"
        print_success "Контрольный пункт сброшен: $name"
    else
        print_warning "jq не найден, невозможно сбросить контрольный пункт"
        return 1
    fi
}

# Проверка, пройден ли контрольный пункт
is_checkpoint_passed() {
    local name="$1"
    local file="${2:-setup_checkpoints.json}"
    
    local status=$(load_checkpoint "$name" "$file")
    [ "$status" = "passed" ]
}


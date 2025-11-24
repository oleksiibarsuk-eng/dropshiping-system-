#!/usr/bin/env bash
set -euo pipefail

# Скрипт для очистки кеша и логов
# Использование: ./scripts/clean_cache.sh

echo "🧹 Очистка кеша и логов..."

# Директории кеша для удаления
CACHE_DIRS=(
  ".cache"
  ".next"
  ".turbo"
  "dist"
  "build"
  "node_modules/.cache"
  ".venv"
  "venv"
  "__pycache__"
)

# Файлы логов для удаления
LOG_PATTERNS=(
  "*.log"
  "*.log.*"
  "npm-debug.log*"
  "yarn-debug.log*"
  "pnpm-debug.log*"
  "yarn-error.log*"
)

# Временные файлы
TEMP_PATTERNS=(
  "*.tmp"
  "*.temp"
  "*.bak"
  "*.backup"
  "*~"
  ".DS_Store"
)

cleaned=0
total_size=0

# Очистка директорий кеша
echo
echo "📁 Очистка директорий кеша..."
for dir in "${CACHE_DIRS[@]}"; do
  if [[ -d "$dir" ]]; then
    size=$(du -sk "$dir" 2>/dev/null | cut -f1 || echo "0")
    total_size=$((total_size + size))
    echo "  Удаление: $dir ($(du -sh "$dir" 2>/dev/null | cut -f1 || echo '0'))"
    rm -rf "$dir"
    cleaned=$((cleaned + 1))
  fi
done

# Очистка файлов логов
echo
echo "📝 Очистка файлов логов..."
for pattern in "${LOG_PATTERNS[@]}"; do
  while IFS= read -r -d '' file; do
    # Пропускаем файлы в node_modules и .git
    if [[ "$file" != *"node_modules"* ]] && [[ "$file" != *".git"* ]]; then
      size=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null || echo "0")
      total_size=$((total_size + size / 1024))
      echo "  Удаление: $file"
      rm -f "$file"
      cleaned=$((cleaned + 1))
    fi
  done < <(find . -type f -name "$pattern" -print0 2>/dev/null || true)
done

# Очистка временных файлов
echo
echo "🗑️  Очистка временных файлов..."
for pattern in "${TEMP_PATTERNS[@]}"; do
  while IFS= read -r -d '' file; do
    # Пропускаем файлы в node_modules и .git
    if [[ "$file" != *"node_modules"* ]] && [[ "$file" != *".git"* ]]; then
      size=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null || echo "0")
      total_size=$((total_size + size / 1024))
      echo "  Удаление: $file"
      rm -f "$file"
      cleaned=$((cleaned + 1))
    fi
  done < <(find . -type f -name "$pattern" -print0 2>/dev/null || true)
done

# Очистка старых summary файлов (старше 7 дней) из tmp
echo
echo "📋 Очистка старых summary файлов (старше 7 дней)..."
if [[ -d "tmp" ]]; then
  if [[ "$(uname)" == "Darwin" ]]; then
    # macOS
    find tmp -name "summary-*.json" -type f -mtime +7 -exec rm -f {} \; 2>/dev/null || true
  else
    # Linux
    find tmp -name "summary-*.json" -type f -mtime +7 -delete 2>/dev/null || true
  fi
  old_count=$(find tmp -name "summary-*.json" -type f -mtime +7 2>/dev/null | wc -l | tr -d ' ')
  if [[ "$old_count" -gt 0 ]]; then
    echo "  Удалено старых summary файлов: $old_count"
    cleaned=$((cleaned + old_count))
  else
    echo "  Старых summary файлов не найдено"
  fi
fi

# Итоги
echo
echo "✅ Очистка завершена!"
echo "   Удалено элементов: $cleaned"
if [[ $total_size -gt 0 ]]; then
  if [[ $total_size -gt 1024 ]]; then
    echo "   Освобождено места: ~$((total_size / 1024)) MB"
  else
    echo "   Освобождено места: ~${total_size} KB"
  fi
else
  echo "   Кеш и логи не найдены"
fi


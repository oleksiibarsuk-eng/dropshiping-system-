# ⚡ Быстрый старт: Мультимодельная сборка

## 🚀 Быстрая сборка за 1 команду

```bash
make build-fast
```

Эта команда запустит 4 модели параллельно:
- 🔍 Линтинг и проверка типов
- 🧪 Тестирование
- ⚡ Сборка Next.js
- 🔒 Проверка безопасности

## 🎯 Все модели одновременно

```bash
# Запуск всех 6 моделей параллельно
make build-all-models

# Или с максимальной параллельностью
make -j6 build-all-models
```

## 📋 Доступные команды

### Основные команды сборки
```bash
make build-fast              # Быстрая параллельная сборка (4 модели)
make build-all-models        # Все 6 моделей параллельно
make build-parallel          # Параллельная сборка через Make
make build-sequential       # Последовательная сборка (fallback)
make build-prod-optimized   # Production сборка с оптимизациями
```

### Отдельные модели
```bash
make model-1-lint      # Линтинг и проверка типов
make model-2-test      # Тестирование
make model-3-build-web # Сборка Next.js приложения
make model-4-audit     # Проверка безопасности
make model-5-docker    # Сборка Docker образов
make model-6-supabase  # Сборка Supabase Functions
```

### Утилиты
```bash
make build-cache       # Настройка кэша для быстрой сборки
make build-watch       # Режим отслеживания изменений
make build-metrics     # Сбор метрик производительности
```

## 🔧 Использование скриптов напрямую

```bash
# Быстрая сборка через скрипт
./scripts/build-fast.sh parallel

# Docker сборка с BuildKit
./scripts/docker-build-fast.sh

# Сбор метрик
./scripts/build-metrics.sh
```

## 📊 Ожидаемое ускорение

- **Параллельная сборка**: 50-70% быстрее
- **С кэшированием**: до 80% быстрее
- **Docker BuildKit**: 60-80% быстрее

## 🐛 Проблемы?

Если параллельная сборка не работает:
```bash
# Используйте последовательный режим
make build-sequential

# Или запустите скрипт напрямую
./scripts/build-fast.sh sequential
```

## 📚 Подробная документация

См. [docs/MULTIMODEL_BUILD_SYSTEM.md](docs/MULTIMODEL_BUILD_SYSTEM.md) для полной документации.


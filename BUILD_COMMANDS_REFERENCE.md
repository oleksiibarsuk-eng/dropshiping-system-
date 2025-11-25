# 🚀 Команды быстрой сборки

## Основные команды сборки

### 1. Быстрая сборка с параллельным выполнением
```bash
make build-fast
```
- Параллельная установка зависимостей (root + web)
- Умное определение необходимости пересборки
- Кэширование для ускорения
- Автоматическое отслеживание метрик

### 2. Сборка с кэшированием зависимостей
```bash
make build-cache
```
- Использует frozen lockfile для стабильности
- Кэширует зависимости между сборками
- Быстрее при повторных сборках

### 3. Инкрементальная сборка в режиме watch
```bash
make build-watch
```
- Запускает dev сервер Next.js
- Автоматическая пересборка при изменениях
- Hot reload для быстрой разработки

### 4. Production сборка со всеми оптимизациями
```bash
make build-prod-optimized
```
- Production режим с оптимизациями
- Минификация и оптимизация кода
- Отключение telemetry
- Отслеживание метрик производительности

### 5. Быстрая Docker сборка с BuildKit
```bash
make docker-build-fast
```
- Использует Docker BuildKit для кэширования
- Параллельная сборка сервисов
- Оптимизированные слои Docker
- Кэширование зависимостей npm

### 6. Метрики производительности сборок
```bash
make build-metrics
```
- Показывает статистику всех сборок
- Среднее, минимальное и максимальное время
- История последних сборок
- Помогает отслеживать производительность

## Дополнительные команды

### Очистка кэша
```bash
scripts/clean_cache.sh
```
Очищает:
- Кэш Next.js (.next)
- Кэш node_modules
- Логи и временные файлы
- Старые summary файлы (старше 7 дней)

### Проверка системы
```bash
make check-tools
```
Проверяет наличие:
- git
- node
- bw (Bitwarden CLI)
- jq
- .gitignore

### Синхронизация переменных окружения
```bash
# Сначала разблокируйте Bitwarden
export BW_SESSION=$(bw unlock --raw)

# Затем синхронизируйте
make sync-env
```

## Рекомендуемый workflow

### Для разработки:
```bash
# 1. Проверка системы
make check-tools

# 2. Очистка кэша (при необходимости)
scripts/clean_cache.sh

# 3. Быстрая сборка
make build-fast

# 4. Запуск в режиме watch
make build-watch
```

### Для production:
```bash
# 1. Очистка
scripts/clean_cache.sh

# 2. Production сборка
make build-prod-optimized

# 3. Проверка метрик
make build-metrics
```

### Для Docker:
```bash
# 1. Быстрая Docker сборка
make docker-build-fast

# 2. Запуск контейнеров
docker-compose up -d

# 3. Просмотр логов
docker-compose logs -f
```

## Советы по производительности

1. **Используйте `build-fast`** для ежедневной разработки
2. **Используйте `build-cache`** если зависимости не изменились
3. **Используйте `build-watch`** для активной разработки с hot reload
4. **Проверяйте `build-metrics`** регулярно для отслеживания производительности
5. **Очищайте кэш** только при проблемах или перед важными сборками

## Устранение проблем

### Сборка медленная?
```bash
# Проверьте метрики
make build-metrics

# Очистите кэш и пересоберите
scripts/clean_cache.sh
make build-fast
```

### Ошибки при сборке?
```bash
# Проверьте систему
make check-tools

# Очистите кэш
scripts/clean_cache.sh

# Переустановите зависимости
make install
make build-fast
```

### Docker сборка не работает?
```bash
# Убедитесь, что BuildKit включен
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# Запустите быструю сборку
make docker-build-fast
```

---

**Последнее обновление**: 2025-01-20


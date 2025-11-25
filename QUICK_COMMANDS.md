# 🚀 Быстрые команды проекта

## Основные команды

### `make setup`
**Полная автоматическая настройка проекта**

Автоматически:
- Проверяет и устанавливает инструменты
- Устанавливает зависимости (Node.js и Python)
- Синхронизирует .env из Bitwarden
- Проверяет подключение к Supabase
- Генерирует отчет о готовности

```bash
make setup
```

### `make setup-interactive`
**Интерактивная настройка (мастер)**

Пошаговая настройка с меню:
- Инструменты разработки
- Управление секретами (Bitwarden)
- Настройка Supabase
- Настройка платформ
- Проверка готовности

```bash
make setup-interactive
```

### `make validate`
**Проверка настройки и готовности системы**

Проверяет:
- Установленные инструменты
- Структуру проекта
- Зависимости
- Bitwarden и API ключи
- Supabase подключение
- n8n workflows
- Документацию

```bash
make validate
```

### `make deploy-all`
**Полное развертывание всех компонентов**

Развертывает:
- AI Router в Supabase
- Web Dashboard (сборка и деплой на Vercel)
- Проверяет n8n workflows
- Выполняет финальную проверку

```bash
make deploy-all
```

## Утилиты

```bash
make sync-env      # Синхронизация .env из Bitwarden
make check-tools   # Проверка установленных инструментов
make install      # Установка зависимостей
```

## Web Dashboard

```bash
make web-install   # Установка зависимостей
make web-dev       # Dev сервер (localhost:3000)
make web-build     # Сборка для production
make web-deploy    # Деплой на Vercel
```

## Типичный workflow

### Первая настройка:
```bash
make setup              # Автоматическая настройка
make validate           # Проверка готовности
make setup-interactive  # Дополнительная настройка платформ
```

### Развертывание:
```bash
make deploy-all         # Развернуть все компоненты
make validate           # Проверить что все работает
```

### Ежедневная работа:
```bash
make sync-env           # Обновить .env из Bitwarden
make validate           # Проверить состояние системы
```

## Обратная совместимость

Старые команды все еще работают:
- `make check` → `make validate`
- `make setup-wizard` → `make setup-interactive`

## Помощь

```bash
make help  # Показать все доступные команды
```

---

**См. также:**
- [SETUP_AUTOMATION.md](docs/SETUP_AUTOMATION.md) - Полная документация
- [QUICK_SETUP_GUIDE.md](QUICK_SETUP_GUIDE.md) - Быстрый старт

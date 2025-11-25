# 🐳 Docker Setup Guide

## Обзор

Проект полностью контейнеризирован с использованием Docker и Docker Compose. Это обеспечивает:
- Единообразное окружение для разработки
- Простой деплой на любой платформе
- Изоляцию зависимостей
- Легкое масштабирование

## Структура Docker конфигурации

### Сервисы

1. **web** - Next.js Web Dashboard (development)
2. **web-prod** - Next.js Web Dashboard (production)
3. **supabase-functions** - Supabase Edge Functions (локальная разработка)
4. **n8n** - Workflow Orchestrator
5. **ollama** - Локальные AI модели (опционально)

## Требования

- Docker Desktop (macOS/Windows) или Docker Engine (Linux)
- Docker Compose v2.0+
- Минимум 4GB RAM
- 10GB свободного места на диске

### Проверка установки

```bash
docker --version
docker-compose --version
```

## Быстрый старт

### 1. Настройка переменных окружения

Создайте файл `.env` в корне проекта:

```bash
# Supabase
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key

# n8n
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=your-secure-password
N8N_ENCRYPTION_KEY=your-encryption-key-min-32-chars
N8N_WEBHOOK_URL=http://localhost:5678

# AI API Keys (для Supabase Functions)
OPENAI_API_KEY=your-openai-key
ANTHROPIC_API_KEY=your-anthropic-key
DEEPSEEK_API_KEY=your-deepseek-key
OPENROUTER_API_KEY=your-openrouter-key
GOOGLE_API_KEY=your-google-key
```

Также создайте `web/.env.local`:

```bash
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

### 2. Запуск всех сервисов

```bash
# Запуск в режиме разработки
make docker-dev

# Или вручную
docker-compose --profile development up -d
```

### 3. Проверка статуса

```bash
make docker-ps
# или
docker-compose ps
```

## Доступ к сервисам

После запуска сервисы будут доступны по следующим адресам:

- **Web Dashboard**: http://localhost:3000
- **n8n**: http://localhost:5678
- **Supabase Functions**: http://localhost:54321
- **Ollama** (если включен): http://localhost:11434

## Режимы работы

### Development режим

Запускает все сервисы с hot-reload и отладкой:

```bash
make docker-dev
```

Включает:
- Web Dashboard с hot-reload
- n8n с персистентным хранилищем
- Supabase Functions для локальной разработки

### Production режим

Запускает оптимизированные production образы:

```bash
make docker-prod
```

Включает:
- Web Dashboard (production build)
- n8n

### С локальными AI моделями

Запускает Ollama для использования локальных моделей:

```bash
make docker-ai-local
```

После запуска Ollama, загрузите модели:

```bash
docker exec -it dropshipping-ollama ollama pull codellama
docker exec -it dropshipping-ollama ollama pull llama3.1
docker exec -it dropshipping-ollama ollama pull deepseek-coder
```

## Основные команды

### Управление контейнерами

```bash
# Сборка образов
make docker-build

# Запуск всех сервисов
make docker-up

# Остановка всех сервисов
make docker-down

# Перезапуск
make docker-restart

# Просмотр логов
make docker-logs

# Статус контейнеров
make docker-ps
```

### Работа с отдельными сервисами

```bash
# Логи конкретного сервиса
docker-compose logs -f web
docker-compose logs -f n8n
docker-compose logs -f supabase-functions

# Перезапуск конкретного сервиса
docker-compose restart web

# Остановка конкретного сервиса
docker-compose stop n8n
```

### Отладка

```bash
# Открыть shell в контейнере
make docker-shell-web
make docker-shell-n8n

# Выполнить команду в контейнере
docker-compose exec web npm run lint
docker-compose exec n8n n8n --version
```

## Очистка

### Остановка и удаление контейнеров

```bash
make docker-down
```

### Полная очистка (контейнеры, образы, volumes)

```bash
make docker-clean
```

⚠️ **Внимание**: Это удалит все данные, включая n8n workflows и Ollama модели!

## Структура файлов

```
.
├── docker-compose.yml          # Основная конфигурация
├── .dockerignore              # Исключения для Docker
├── web/
│   ├── Dockerfile             # Production образ
│   └── Dockerfile.dev         # Development образ
└── supabase/
    └── functions/
        └── Dockerfile         # Supabase Edge Functions
```

## Volumes

Docker Compose создает следующие volumes:

- `n8n_data` - хранилище n8n workflows и конфигурации
- `ollama_data` - загруженные AI модели Ollama

Данные сохраняются между перезапусками контейнеров.

## Сети

Все сервисы подключены к сети `dropshipping-network`, что позволяет им общаться друг с другом по именам сервисов:

- `web` может обращаться к `n8n` по адресу `http://n8n:5678`
- `supabase-functions` может обращаться к `web` по адресу `http://web:3000`

## Troubleshooting

### Порт уже занят

Если порт занят, измените маппинг портов в `docker-compose.yml`:

```yaml
ports:
  - "3001:3000"  # Вместо 3000:3000
```

### Недостаточно памяти

Увеличьте лимит памяти в Docker Desktop:
- Settings → Resources → Memory → минимум 4GB

### Ошибки при сборке

```bash
# Очистить кэш и пересобрать
docker-compose build --no-cache
```

### Проблемы с правами доступа

На Linux может потребоваться:

```bash
sudo usermod -aG docker $USER
# Перелогиниться после этого
```

### n8n не запускается

Проверьте переменные окружения:

```bash
docker-compose exec n8n env | grep N8N
```

Убедитесь, что `N8N_ENCRYPTION_KEY` имеет минимум 32 символа.

## Production деплой

### Подготовка

1. Обновите переменные окружения для production
2. Используйте production профиль:

```bash
docker-compose --profile production up -d
```

### Рекомендации для production

- Используйте внешний Supabase (не локальный)
- Настройте reverse proxy (nginx/traefik) для HTTPS
- Используйте секреты Docker или внешний менеджер секретов
- Настройте мониторинг и логирование
- Регулярно обновляйте образы

## Интеграция с CI/CD

Пример GitHub Actions workflow:

```yaml
name: Build and Deploy

on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build images
        run: docker-compose build
      - name: Push to registry
        run: |
          docker tag dropshipping-web:latest your-registry/web:latest
          docker push your-registry/web:latest
```

## См. также

- [SETUP_SUPABASE.md](SETUP_SUPABASE.md) - Настройка Supabase
- [SETUP_N8N.md](SETUP_N8N.md) - Настройка n8n
- [WEB_SETUP_GUIDE.md](../WEB_SETUP_GUIDE.md) - Настройка Web Dashboard


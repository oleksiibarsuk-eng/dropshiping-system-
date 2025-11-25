# 🐳 Docker Quick Start

## Быстрый запуск за 2 минуты

### 1. Настройте переменные окружения

```bash
# Создайте .env файл
cp .env.example .env

# Создайте web/.env.local
cp web/.env.local.example web/.env.local
```

Заполните реальными значениями:
- `SUPABASE_URL` - URL вашего Supabase проекта
- `SUPABASE_SERVICE_ROLE_KEY` - Service role key
- `NEXT_PUBLIC_SUPABASE_URL` - URL проекта
- `NEXT_PUBLIC_SUPABASE_ANON_KEY` - Anon key
- `N8N_BASIC_AUTH_PASSWORD` - Пароль для n8n (измените!)
- `N8N_ENCRYPTION_KEY` - Ключ шифрования (минимум 32 символа)

### 2. Запустите все сервисы

```bash
make docker-dev
```

### 3. Откройте в браузере

- **Web Dashboard**: http://localhost:3000
- **n8n**: http://localhost:5678 (логин: admin, пароль из .env)
- **Supabase Functions**: http://localhost:54321

## Основные команды

```bash
# Запуск
make docker-dev          # Режим разработки
make docker-prod         # Production режим
make docker-up           # Запуск всех сервисов

# Управление
make docker-down         # Остановка
make docker-restart      # Перезапуск
make docker-logs         # Просмотр логов
make docker-ps           # Статус контейнеров

# Очистка
make docker-clean        # Удалить все (контейнеры, образы, volumes)
```

## С локальными AI моделями (Ollama)

```bash
# Запуск с Ollama
make docker-ai-local

# Загрузка моделей
docker exec -it dropshipping-ollama ollama pull codellama
docker exec -it dropshipping-ollama ollama pull llama3.1
docker exec -it dropshipping-ollama ollama pull deepseek-coder
```

## Troubleshooting

### Порт занят
Измените порты в `docker-compose.yml`:
```yaml
ports:
  - "3001:3000"  # Вместо 3000:3000
```

### Ошибки при сборке
```bash
docker-compose build --no-cache
```

### Просмотр логов конкретного сервиса
```bash
docker-compose logs -f web
docker-compose logs -f n8n
```

## Подробная документация

📖 [docs/DOCKER_SETUP.md](docs/DOCKER_SETUP.md) - Полное руководство


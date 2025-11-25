# Dockerfile для Supabase Edge Functions
# Использует Deno runtime для выполнения Edge Functions
# 
# Примечание: В production Edge Functions развертываются через Supabase Cloud.
# Этот Dockerfile предназначен для локальной разработки и тестирования.

FROM denoland/deno:1.40.0

WORKDIR /app

# Копируем все Edge Functions
COPY . /app

# Устанавливаем переменные окружения
ENV DENO_DIR=/app/.deno
ENV DENO_ENV=development
ENV PORT=54321

# Expose порт для Edge Functions (стандартный порт Supabase)
EXPOSE 54321

# Команда для запуска Edge Functions локально
# Используем простой HTTP сервер для маршрутизации
CMD ["deno", "run", "--allow-net", "--allow-env", "--allow-read", "--allow-write", "--watch", "server.ts"]


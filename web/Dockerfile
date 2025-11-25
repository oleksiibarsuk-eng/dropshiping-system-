# Multi-stage build для оптимизации размера образа
FROM node:18-alpine AS base

# Установка зависимостей только если нужно
RUN apk add --no-cache libc6-compat
WORKDIR /app

# ============================================
# Dependencies stage
# ============================================
FROM base AS deps
# Копируем файлы зависимостей
COPY package.json package-lock.json* ./
# Используем BuildKit cache mount для ускорения установки зависимостей
RUN --mount=type=cache,target=/root/.npm \
  if [ -f package-lock.json ]; then npm ci; \
  else echo "Lockfile not found." && exit 1; \
  fi

# ============================================
# Builder stage
# ============================================
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Отключаем telemetry Next.js
ENV NEXT_TELEMETRY_DISABLED 1

# Собираем приложение с кэшированием
# Используем cache mount для node_modules и .next кэша
RUN --mount=type=cache,target=/app/.next/cache \
  npm run build

# ============================================
# Runner stage
# ============================================
FROM base AS runner
WORKDIR /app

ENV NODE_ENV production
ENV NEXT_TELEMETRY_DISABLED 1

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# Копируем только необходимые файлы
COPY --from=builder /app/public ./public

# Копируем standalone файлы если они есть, иначе используем обычную структуру
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000

ENV PORT 3000
ENV HOSTNAME "0.0.0.0"

CMD ["node", "server.js"]


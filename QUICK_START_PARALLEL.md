# ⚡ Быстрый старт с параллельным выполнением

## 🎯 Цель

Запустить проект с параллельным выполнением задач между несколькими AI моделями для ускорения процесса.

---

## 🚀 Шаг 1: Ознакомьтесь с планом

Прочитайте [PARALLEL_START_PLAN.md](PARALLEL_START_PLAN.md) для понимания распределения задач.

---

## 📋 Шаг 2: Начните с критических задач

### Модель 1: GPT-3.5 Turbo (Группа 1)

**Задачи:**
```bash
# 1. Проверка системных требований
make check-tools

# 2. Установка зависимостей (если Node.js установлен)
make install
make web-install

# 3. Проверка структуры проекта
ls -la docs/ n8n-workflows/ prompts/ scripts/ config/
```

### Модель 2: GPT-5.1 / DeepSeek (Группа 2)

**Задачи:**
```bash
# 1. Настройка Supabase
# - Создайте проект на supabase.com
# - Получите SUPABASE_URL и SUPABASE_ANON_KEY

# 2. Создание .env.local
cd web
cp .env.local.example .env.local
# Отредактируйте .env.local с вашими ключами

# 3. Синхронизация секретов
export BW_SESSION=$(bw unlock --raw)
make sync-env
```

### Модель 3: GPT-5.1 / DeepSeek (Группа 3)

**Задачи:**
```bash
# 1. Запуск dev сервера
make web-dev

# 2. Проверка в браузере
# Откройте http://localhost:3000
```

---

## 🔄 Шаг 3: Параллельное выполнение

### Одновременно можно выполнять:

1. **Группа 1** (GPT-3.5) + **Группа 4** (GPT-3.5) - независимые задачи
2. **Группа 2** (GPT-5.1/DeepSeek) - после завершения Группы 1
3. **Группа 3** (GPT-5.1/DeepSeek) - после завершения Группы 2
4. **Группа 5** (GPT-5.1) + **Группа 6** (Ollama/DeepSeek) - независимые задачи

---

## 📊 Шаг 4: Отслеживание прогресса

Проверьте статус выполнения:

```bash
cat PROJECT_START_STATUS.json
```

Или используйте скрипт (если создан):

```bash
./scripts/check_start_status.sh
```

---

## ✅ Минимальный набор для запуска

Для быстрого старта Web Dashboard достаточно:

- [x] Группа 1: Инфраструктура
- [x] Группа 2: Конфигурация
- [x] Группа 3: Web Dashboard

**Время**: ~1-2 часа

---

## 🔗 Полезные ссылки

- [PARALLEL_START_PLAN.md](PARALLEL_START_PLAN.md) - Полный план
- [START_HERE.md](START_HERE.md) - Быстрый старт
- [UPDATE_GUIDE.md](UPDATE_GUIDE.md) - Обновление зависимостей

---

**Вопросы?** Смотрите [PARALLEL_START_PLAN.md](PARALLEL_START_PLAN.md) для детальной информации.


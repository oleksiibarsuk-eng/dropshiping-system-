# Настройка Coding Agent с GPT-5.1

## Обзор

Coding Agent - это автоматизированный инструмент разработки на основе GPT-5.1 и OpenAI Agents SDK, который может:

- **Создавать новые проекты** с нуля по описанию
- **Редактировать существующий код** через `apply_patch`
- **Выполнять shell команды** для установки зависимостей и запуска проектов
- **Искать информацию в интернете** для получения актуальной документации
- **Использовать Context7 MCP** для доступа к актуальной документации (опционально)

Основано на примере из [OpenAI Cookbook](https://github.com/openai/openai-cookbook/blob/main/examples/Build_a_coding_agent_with_GPT-5.1.ipynb).

## ⚠️ Важные принципы использования

- **Безопасность**: Все shell команды выполняются в изолированной рабочей директории
- **Подтверждение**: По умолчанию требуется подтверждение перед выполнением команд (можно отключить через `SHELL_AUTO_APPROVE=1`)
- **Виртуальное окружение**: Рекомендуется использовать виртуальное окружение Python
- **API ключ**: Требуется валидный OpenAI API ключ с доступом к GPT-5.1

## 💰 Стоимость использования

GPT-5.1 - это премиум модель с высокой стоимостью:
- **Input**: ~$0.005-0.015 за 1K tokens
- **Output**: ~$0.015-0.045 за 1K tokens

Для простых задач рекомендуется использовать более дешевые модели через `--model` параметр:
- `gpt-4o` - ~$0.0025-0.003 за 1K tokens
- `gpt-4o-mini` - ~$0.00015-0.00025 за 1K tokens

## ⏱️ Оценка трудоёмкости

~15-30 минут для первоначальной настройки.

## 📋 Требования

- Python 3.8 или выше
- pip3
- OpenAI API ключ с доступом к GPT-5.1 (или другой модели)
- Интернет соединение (для web_search tool)

## 🚀 Быстрая установка

### 1. Автоматическая установка

```bash
# Переход в директорию проекта
cd /path/to/dropshiping-system--2

# Запуск скрипта установки
bash scripts/setup_coding_agent.sh
```

### 2. Ручная установка

```bash
# Создание виртуального окружения (рекомендуется)
python3 -m venv venv
source venv/bin/activate  # На macOS/Linux
# или
venv\Scripts\activate  # На Windows

# Установка зависимостей
pip install --upgrade pip
pip install -r requirements.txt
```

### 3. Настройка API ключа

```bash
# Вариант 1: Экспорт переменной окружения
export OPENAI_API_KEY="sk-..."

# Вариант 2: Добавление в .env файл
echo "OPENAI_API_KEY=sk-..." >> .env

# Вариант 3: Использование скрипта для Bitwarden
bash scripts/add_openai_key_to_bitwarden.sh
```

## 📖 Использование

### Базовое использование

```bash
# Простой запуск с промптом
python3 scripts/coding_agent.py "Создай простое React приложение с компонентом счетчика"

# Запуск с указанием рабочей директории
python3 scripts/coding_agent.py "Создай REST API на FastAPI" --workspace ./my-api-project

# Использование другой модели (более дешевой)
python3 scripts/coding_agent.py "Создай простой скрипт на Python" --model gpt-4o-mini
```

### Параметры командной строки

```bash
python3 scripts/coding_agent.py [PROMPT] [OPTIONS]

Аргументы:
  PROMPT              Задача для агента (если не указан, будет запрошен интерактивно)

Опции:
  --workspace PATH    Директория для работы (по умолчанию: coding-agent-workspace)
  --model MODEL       Модель OpenAI (по умолчанию: gpt-5.1)
  --no-web-search     Отключить поиск в интернете
  --no-shell          Отключить выполнение shell команд
  --no-apply-patch    Отключить редактирование файлов
```

### Примеры использования

#### Пример 1: Создание нового проекта

```bash
python3 scripts/coding_agent.py \
  "Создай простое веб-приложение на Next.js с компонентом списка задач (todo list)" \
  --workspace ./todo-app
```

#### Пример 2: Редактирование существующего проекта

```bash
# Перейдите в директорию проекта
cd existing-project

# Запустите агента с задачей по улучшению
python3 ../scripts/coding_agent.py \
  "Добавь TypeScript типы ко всем компонентам и исправь ошибки линтера" \
  --workspace .
```

#### Пример 3: Автоматическое подтверждение команд

```bash
# Для CI/CD или автоматизации
export SHELL_AUTO_APPROVE=1
python3 scripts/coding_agent.py "Создай проект и запусти тесты"
```

#### Пример 4: Использование дешевой модели для простых задач

```bash
python3 scripts/coding_agent.py \
  "Создай простой скрипт для очистки временных файлов" \
  --model gpt-4o-mini
```

## 🔧 Интеграция с проектом

### Использование через n8n workflow

Coding Agent можно интегрировать в n8n workflow для автоматизации:

```javascript
// Пример n8n Function Node
const { exec } = require('child_process');
const util = require('util');
const execPromise = util.promisify(exec);

const prompt = $json.prompt || "Создай скрипт для автоматизации";
const workspace = $json.workspace || "./coding-agent-workspace";

try {
  const { stdout, stderr } = await execPromise(
    `python3 scripts/coding_agent.py "${prompt}" --workspace ${workspace} --model gpt-4o-mini`,
    { cwd: '/path/to/project' }
  );
  
  return {
    json: {
      success: true,
      output: stdout,
      error: stderr
    }
  };
} catch (error) {
  return {
    json: {
      success: false,
      error: error.message
    }
  };
}
```

### Использование через Supabase Edge Function

Можно создать Edge Function для вызова coding agent:

```typescript
// supabase/functions/coding-agent/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts"

serve(async (req) => {
  const { prompt, workspace, model } = await req.json()
  
  // Вызов Python скрипта через Deno
  const command = new Deno.Command("python3", {
    args: [
      "scripts/coding_agent.py",
      prompt,
      "--workspace", workspace || "coding-agent-workspace",
      "--model", model || "gpt-4o-mini"
    ],
    cwd: Deno.cwd()
  })
  
  const { code, stdout, stderr } = await command.output()
  
  return new Response(
    JSON.stringify({
      success: code === 0,
      output: new TextDecoder().decode(stdout),
      error: new TextDecoder().decode(stderr)
    }),
    { headers: { "Content-Type": "application/json" } }
  )
})
```

## 🛠️ Доступные инструменты

### 1. Shell Tool

Выполняет shell команды в изолированной рабочей директории.

**Использование:**
- Установка зависимостей (`npm install`, `pip install`)
- Запуск сборки (`npm run build`, `python setup.py`)
- Запуск тестов (`npm test`, `pytest`)

**Безопасность:**
- Все команды выполняются в `workspace_dir`
- Требуется подтверждение (если не установлен `SHELL_AUTO_APPROVE=1`)
- Поддерживается timeout для длительных операций

### 2. Web Search Tool

Ищет актуальную информацию в интернете.

**Использование:**
- Поиск актуальной документации
- Проверка лучших практик
- Поиск примеров кода

### 3. Apply Patch Tool

Редактирует файлы в рабочей директории.

**Использование:**
- Создание новых файлов
- Редактирование существующих файлов
- Рефакторинг кода

## 📁 Структура файлов

```
dropshiping-system--2/
├── scripts/
│   ├── coding_agent.py          # Основной скрипт агента
│   └── setup_coding_agent.sh    # Скрипт установки
├── requirements.txt              # Python зависимости
├── coding-agent-workspace/       # Рабочая директория (создается автоматически)
│   └── README.md
└── docs/
    └── SETUP_CODING_AGENT.md     # Эта документация
```

## 🔒 Безопасность

### Рекомендации

1. **Изоляция**: Всегда используйте отдельную рабочую директорию
2. **Подтверждение**: Не отключайте подтверждение команд в продакшене
3. **Ограничения**: Устанавливайте timeout для длительных операций
4. **API ключ**: Храните API ключ в безопасном месте (Bitwarden, 1Password)
5. **Виртуальное окружение**: Используйте venv для изоляции зависимостей

### Ограничения

- Команды выполняются в локальной среде (не в sandbox)
- Для продакшена рекомендуется использовать Docker контейнеры
- Web search может делать запросы к внешним ресурсам

## 🐛 Устранение неполадок

### Ошибка: "OPENAI_API_KEY not set"

**Решение:**

```bash
export OPENAI_API_KEY="sk-..."
# или добавьте в .env файл
```

### Ошибка: "ModuleNotFoundError: No module named 'agents'"

**Решение:**
```bash
pip install -r requirements.txt
# или
pip install openai-agents openai
```

### Ошибка: "gpt-5.1 is not available"

**Решение:**
- Проверьте доступность модели в вашем аккаунте OpenAI
- Используйте другую модель: `--model gpt-4o` или `--model gpt-4o-mini`

### Команды не выполняются

**Решение:**
- Проверьте права доступа к рабочей директории
- Убедитесь, что команды корректны для вашей ОС
- Проверьте логи в выводе агента

## 📊 Мониторинг использования

### Отслеживание затрат

Для мониторинга использования API рекомендуется:

1. **Логирование в Supabase:**
```python
# Добавьте в coding_agent.py логирование
await supabase.from('ai_usage_metrics').insert({
    model_used: model,
    tokens_used: tokens_used,
    cost: cost,
    task_type: 'coding_agent',
    success: True
})
```

2. **Использование OpenAI Dashboard:**
- Отслеживайте использование через [OpenAI Dashboard](https://platform.openai.com/usage)

3. **Локальное логирование:**
```python
# Добавьте логирование в файл
import logging
logging.basicConfig(filename='coding_agent.log', level=logging.INFO)
```

## 🔗 Связанные документы

- [SETUP_OPENAI.md](SETUP_OPENAI.md) - Настройка OpenAI API
- [AI_MODELS_OPTIMIZATION.md](AI_MODELS_OPTIMIZATION.md) - Оптимизация использования моделей
- [CURSOR_AI_INTEGRATION.md](CURSOR_AI_INTEGRATION.md) - Интеграция Cursor AI
- [KB_TECH_DOCS.md](KB_TECH_DOCS.md) - Техническая документация

## 📚 Дополнительные ресурсы

- [OpenAI Agents SDK Documentation](https://openai.github.io/openai-agents-python/)
- [OpenAI Cookbook - Coding Agent Example](https://github.com/openai/openai-cookbook/blob/main/examples/Build_a_coding_agent_with_GPT-5.1.ipynb)
- [OpenAI API Reference](https://platform.openai.com/docs/api-reference)

## 💡 Примеры использования в проекте

### Автоматизация создания n8n workflows

```bash
python3 scripts/coding_agent.py \
  "Создай n8n workflow для автоматизации загрузки продуктов из AutoDS в Shopify. Workflow должен включать: 1) Webhook trigger, 2) AutoDS API node для получения продуктов, 3) Shopify API node для создания листингов, 4) Telegram notification node для уведомлений" \
  --workspace ./n8n-workflows/auto-product-sync
```

### Генерация документации

```bash
python3 scripts/coding_agent.py \
  "Создай скрипт на Python для автоматической генерации документации из комментариев в коде. Скрипт должен парсить .py файлы и создавать Markdown документацию" \
  --workspace ./scripts \
  --model gpt-4o-mini
```

### Оптимизация существующего кода

```bash
python3 scripts/coding_agent.py \
  "Проанализируй код в директории scripts/ и оптимизируй его: добавь обработку ошибок, улучши читаемость, добавь type hints где возможно" \
  --workspace ./scripts \
  --model gpt-4o
```

---

**Дата создания:** 2024-12-19  
**Версия:** 1.0.0


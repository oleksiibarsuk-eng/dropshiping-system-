# План автоматизации запуска проекта через Cursor

**Дата создания**: 2025-01-20  
**Версия**: 2.0 (с параллельным выполнением и контрольными пунктами)

## Цель

Создать систему автореализации проекта с параллельным выполнением задач, контрольными пунктами, retry механизмом и интеграцией с Chrome браузером для автоматизации настройки платформ.

---

## Новые возможности версии 2.0

### Параллельное выполнение
- Независимые задачи выполняются параллельно
- Ускорение процесса настройки в 2-3 раза
- Автоматическое определение зависимостей между задачами

### Контрольные пункты (Checkpoints)
- Проверка после каждой фазы
- Автоматическая перепроверка результатов
- Сохранение статуса в checkpoint файл
- Продолжение только после успешного прохождения

### Retry механизм
- Автоматический retry при ошибках (до 3 попыток)
- Экспоненциальная задержка между попытками
- Логирование всех попыток
- Продолжение после успешного retry

### Интеграция с Chrome
- Автоматическая установка Chrome/Chromium
- Использование Puppeteer для Node.js задач
- Использование Selenium для Python задач
- Автоматическая настройка платформ через браузер

---

## Компоненты плана

### 1. Главный скрипт настройки (scripts/setup_project.sh)

**Улучшения**:
- Флаг `--parallel` для параллельного выполнения
- Флаг `--checkpoints` для включения контрольных пунктов
- Флаг `--retry` для включения retry механизма
- Функция `retry_with_backoff()` для повторных попыток
- Функция `checkpoint()` для контрольных пунктов
- Функция `run_parallel()` для параллельного выполнения
- Интеграция с Chrome через Puppeteer/Selenium

### 2. Скрипт проверки готовности (scripts/check_system_ready.sh)

**Улучшения**:
- Проверка установки Chrome/Chromium
- Проверка установки Puppeteer
- Проверка установки Selenium
- Проверка настроенных платформ через браузерную автоматизацию
- Проверка развернутых Edge Functions
- Проверка состояния базы данных

### 3. Скрипт установки браузерных инструментов (scripts/install_browser_tools.sh)

**Новый файл**:
- Установка Chrome/Chromium через Homebrew
- Установка Puppeteer (npm install puppeteer)
- Установка Selenium (pip install selenium)
- Установка ChromeDriver
- Проверка работоспособности

### 4. Скрипт параллельной настройки платформ (scripts/setup_platforms_parallel.sh)

**Новый файл**:
- Параллельная настройка платформ через Chrome
- Использование существующих скриптов:
  - `setup_shopify_automation.js` (Puppeteer)
  - `get_shopify_keys_auto.py` (Selenium)
- Retry при ошибках
- Контрольные пункты после каждой платформы

### 5. Главный скрипт автореализации (scripts/auto_setup.sh)

**Улучшения**:
- Параллельное выполнение независимых задач
- Контрольные пункты после каждой фазы
- Retry механизм при ошибках
- Интеграция с Chrome для автоматизации платформ

---

## Структура параллельного выполнения

### Фаза 1: Инфраструктура (параллельно)

**Задачи выполняются одновременно**:
1. Установка инструментов (Homebrew)
2. Проверка структуры проекта
3. Установка зависимостей (Node.js + Python)

**Контрольный пункт**: Все инструменты установлены, структура создана, зависимости установлены

### Фаза 2: Базовые сервисы (параллельно)

**Задачи выполняются одновременно**:
1. Настройка Bitwarden
2. Настройка Supabase
3. Установка браузерных инструментов (Chrome, Puppeteer, Selenium)

**Контрольный пункт**: Bitwarden разблокирован, Supabase подключен, Chrome готов

### Фаза 3: Web Dashboard (последовательно)

**Задачи выполняются последовательно**:
1. Установка зависимостей web
2. Настройка .env.local
3. Запуск dev сервера для проверки

**Контрольный пункт**: Web Dashboard запускается без ошибок

### Фаза 4: Платформы (параллельно через Chrome)

**Задачи выполняются одновременно через браузерную автоматизацию**:
1. Настройка Shopify (setup_shopify_automation.js)
2. Настройка eBay (через Chrome)
3. Настройка Meta (через Chrome)
4. Настройка AutoDS (через Chrome)

**Контрольный пункт**: Все платформы настроены, API ключи сохранены в Bitwarden

### Фаза 5: Интеграции (последовательно)

**Задачи выполняются последовательно**:
1. Развертывание AI Router
2. Импорт n8n workflows
3. Финальная проверка

**Контрольный пункт**: Все интеграции работают

---

## Retry механизм

### Реализация

```bash
# Функция retry с экспоненциальной задержкой
retry_with_backoff() {
  local cmd="$1"
  local max_attempts="${2:-3}"
  local attempt=1
  local base_delay=5
  
  while [ $attempt -le $max_attempts ]; do
    if eval "$cmd"; then
      return 0
    fi
    
    if [ $attempt -lt $max_attempts ]; then
      local delay=$((base_delay * attempt))
      warning "Ошибка, повтор через ${delay}с (попытка $attempt/$max_attempts)..."
      sleep $delay
    fi
    
    attempt=$((attempt + 1))
  done
  
  error "Не удалось выполнить после $max_attempts попыток"
  return 1
}
```

### Использование

```bash
# Пример использования
retry_with_backoff "npm install" 3
retry_with_backoff "supabase functions deploy ai-router" 3
retry_with_backoff "node scripts/setup_shopify_automation.js" 3
```

---

## Контрольные пункты

### Реализация

```bash
# Функция контрольного пункта
checkpoint() {
  local checkpoint_name="$1"
  local validation_cmd="$2"
  local checkpoint_file="setup_checkpoints.json"
  
  info "Контрольный пункт: $checkpoint_name"
  
  if retry_with_backoff "$validation_cmd" 3; then
    save_checkpoint "$checkpoint_name" "passed" "$checkpoint_file"
    success "✅ Контрольный пункт пройден: $checkpoint_name"
    return 0
  else
    save_checkpoint "$checkpoint_name" "failed" "$checkpoint_file"
    error "❌ Контрольный пункт не пройден: $checkpoint_name"
    
    # Предложение исправить вручную
    if [ "$NON_INTERACTIVE" != "true" ]; then
      read -p "Исправить ошибку и повторить? (y/n): " retry_choice
      if [[ $retry_choice =~ ^[Yy]$ ]]; then
        return checkpoint "$checkpoint_name" "$validation_cmd"
      fi
    fi
    
    return 1
  fi
}

# Сохранение статуса контрольного пункта
save_checkpoint() {
  local name="$1"
  local status="$2"
  local file="$3"
  
  if command -v jq >/dev/null 2>&1; then
    if [ ! -f "$file" ]; then
      echo "{}" > "$file"
    fi
    jq ". + {\"$name\": {\"status\": \"$status\", \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}}" "$file" > "${file}.tmp" && mv "${file}.tmp" "$file"
  fi
}
```

### Примеры контрольных пунктов

```bash
# После фазы 1
checkpoint "phase_1_infrastructure" "
  command -v node >/dev/null && \
  command -v python3 >/dev/null && \
  [ -d node_modules ] && \
  python3 -c 'import openai' 2>/dev/null
"

# После фазы 2
checkpoint "phase_2_services" "
  [ -n \"\${BW_SESSION:-}\" ] && \
  supabase projects list &>/dev/null && \
  command -v google-chrome >/dev/null
"

# После фазы 4 (платформы)
checkpoint "phase_4_platforms" "
  bw get item 'Shopify API' &>/dev/null && \
  bw get item 'eBay PROD' &>/dev/null && \
  bw get item 'Meta Business' &>/dev/null
"
```

---

## Интеграция с Chrome

### Установка браузерных инструментов

**Файл**: `scripts/install_browser_tools.sh`

```bash
#!/usr/bin/env bash
# Установка браузерных инструментов для автоматизации

# Установка Chrome через Homebrew
if ! command -v google-chrome >/dev/null 2>&1; then
  brew install --cask google-chrome
fi

# Установка Puppeteer
if [ ! -d "node_modules/puppeteer" ]; then
  npm install puppeteer
fi

# Установка Selenium
if ! python3 -c "import selenium" 2>/dev/null; then
  pip3 install selenium webdriver-manager
fi

# Проверка работоспособности
node -e "const puppeteer = require('puppeteer'); console.log('Puppeteer OK')"
python3 -c "import selenium; print('Selenium OK')"
```

### Использование существующих скриптов

**Shopify через Puppeteer**:
```bash
node scripts/setup_shopify_automation.js
```

**Shopify через Selenium**:
```bash
python3 scripts/get_shopify_keys_auto.py
```

**Параллельное выполнение**:
```bash
# Запуск всех платформ параллельно
(
  node scripts/setup_shopify_automation.js &
  python3 scripts/get_ebay_keys_auto.py &
  node scripts/setup_meta_automation.js &
  python3 scripts/get_autods_keys_auto.py &
  wait
)
```

---

## Обновление Makefile

**Новые команды**:

```makefile
.PHONY: auto-setup
auto-setup:
	@echo "🚀 Полностью автоматическая настройка проекта (параллельно)..."
	@./scripts/auto_setup.sh --non-interactive --parallel --checkpoints --retry

.PHONY: auto-setup-parallel
auto-setup-parallel:
	@echo "⚡ Параллельная настройка с контрольными пунктами..."
	@./scripts/auto_setup.sh --parallel --checkpoints

.PHONY: install-browser-tools
install-browser-tools:
	@echo "🌐 Установка браузерных инструментов..."
	@./scripts/install_browser_tools.sh

.PHONY: setup-platforms-parallel
setup-platforms-parallel:
	@echo "🔄 Параллельная настройка платформ через Chrome..."
	@./scripts/setup_platforms_parallel.sh

.PHONY: check-checkpoints
check-checkpoints:
	@echo "✅ Проверка контрольных пунктов..."
	@cat setup_checkpoints.json | jq '.'
```

---

## Файлы для создания/обновления

### Новые файлы:
1. `scripts/auto_setup.sh` - главный скрипт с параллельным выполнением
2. `scripts/install_browser_tools.sh` - установка Chrome инструментов
3. `scripts/setup_platforms_parallel.sh` - параллельная настройка платформ
4. `scripts/checkpoint_utils.sh` - утилиты для контрольных пунктов
5. `AUTO_SETUP_GUIDE.md` - документация

### Обновляемые файлы:
1. `scripts/setup_project.sh` - добавить параллельность и контрольные пункты
2. `scripts/check_system_ready.sh` - добавить проверку браузерных инструментов
3. `Makefile` - добавить новые команды
4. `.gitignore` - добавить `setup_checkpoints.json`

---

## Использование

### Полная автоматическая настройка (параллельно):
```bash
make auto-setup
```

### С установкой браузерных инструментов:
```bash
make install-browser-tools
make auto-setup
```

### Параллельная настройка платформ:
```bash
make setup-platforms-parallel
```

### Проверка контрольных пунктов:
```bash
make check-checkpoints
```

### Продолжение после ошибки:
```bash
make auto-setup --resume
```

---

## Ожидаемый результат

После выполнения:
- ✅ Параллельное выполнение ускоряет процесс в 2-3 раза
- ✅ Контрольные пункты гарантируют качество настройки
- ✅ Retry механизм обрабатывает временные ошибки
- ✅ Chrome автоматизация настраивает платформы без ручного вмешательства
- ✅ Все необходимые инструменты устанавливаются автоматически
- ✅ Детальное логирование всех операций
- ✅ Возможность продолжения после остановки

---

---

## Использование AI моделей

### Стратегия выбора моделей

Проект использует многоуровневую стратегию:

1. **Ollama (локально)** - приоритет 1 (бесплатно)
   - `codellama` - для кода
   - `llama3.1` - для текста
   - Fallback на DeepSeek если недоступна

2. **DeepSeek** - приоритет 2 (очень дешево)
   - `deepseek-chat-v3` - генерация контента ($0.00014/1K)
   - `deepseek-coder-v3` - генерация кода ($0.00014/1K)
   - `deepseek-reasoner-v1` - сложный анализ ($0.00055/1K)

3. **Gemini 2.0 Flash** - приоритет 3 (для проверки)
   - `gemini-2.0-flash` - проверка качества ($0.000075/1K)
   - Используется периодически для валидации

4. **GPT-5.1** - приоритет 4 (премиум)
   - Только для критических задач (архитектура, стратегия)
   - $0.005/1K (через OpenRouter)

### Автоматический выбор

AI Router (`supabase/functions/ai-router`) автоматически выбирает оптимальную модель:
- Проверяет доступность Ollama
- Выбирает DeepSeek для большинства задач
- Использует Gemini для проверки
- GPT-5.1 только для архитектуры и стратегии

**См. также**: `docs/AI_MODELS_STRATEGY.md`

---

**Последнее обновление**: 2025-01-20 (версия 2.1)

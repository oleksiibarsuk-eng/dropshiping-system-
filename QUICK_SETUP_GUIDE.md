# 🚀 Быстрый гайд по настройке

## Шаг 1: Установка Node.js

### Вариант A: Через официальный установщик (рекомендуется)

1. Перейдите на https://nodejs.org/
2. Скачайте **LTS версию** для macOS
3. Откройте скачанный `.pkg` файл
4. Следуйте инструкциям установщика
5. Проверьте установку:
   ```bash
   node --version
   npm --version
   ```

### Вариант B: Через Homebrew (если есть подключение к GitHub)

```bash
brew install node pnpm
npm install -g supabase
```

## Шаг 2: Установка инструментов Node.js

После установки Node.js выполните:

```bash
./install_nodejs_tools.sh
```

Или вручную:

```bash
npm install -g pnpm supabase
pnpm install
```

## Шаг 3: Настройка Bitwarden

### Разблокировка Bitwarden:

```bash
export BW_SESSION=$(bw unlock --raw)
```

**Важно:** Вам потребуется ввести мастер-пароль Bitwarden.

### Синхронизация .env файла:

```bash
make sync-env
```

Или напрямую:

```bash
./scripts/sync_env.sh
```

## Шаг 4: Проверка готовности

```bash
make check
```

## Шаг 5: Интерактивная настройка

```bash
make setup-wizard
```

## 📋 Полный чеклист

После выполнения шагов 1-3:

- [ ] Node.js установлен
- [ ] pnpm установлен
- [ ] Supabase CLI установлен
- [ ] Node.js зависимости установлены (`pnpm install`)
- [ ] Bitwarden разблокирован
- [ ] .env файл синхронизирован
- [ ] Проверка готовности пройдена (`make check`)

## 🔗 Полезные ссылки

- [SETUP_AUTOMATION.md](docs/SETUP_AUTOMATION.md) - Полная документация
- [PHASE_0_CHECKLIST.md](docs/PHASE_0_CHECKLIST.md) - Чеклист настройки платформ
- [SETUP_PROGRESS.md](SETUP_PROGRESS.md) - Текущий прогресс

## ⚠️ Решение проблем

### Node.js не устанавливается

- Проверьте версию macOS (требуется macOS 10.15+)
- Скачайте установщик напрямую с nodejs.org
- Проверьте права доступа к папке Applications

### Bitwarden не разблокируется

- Убедитесь, что Bitwarden CLI установлен: `brew install bitwarden-cli`
- Проверьте подключение к интернету
- Используйте правильный мастер-пароль

### Проблемы с зависимостями

- Очистите кэш: `pnpm store prune`
- Удалите node_modules: `rm -rf node_modules`
- Переустановите: `pnpm install`

# 🔄 Руководство по обновлению проекта

## 🚀 Быстрое обновление

### Обновить всё за одну команду:

```bash
make update
```

Эта команда обновит:
- ✅ Корневые зависимости (package.json)
- ✅ Web dashboard зависимости (web/package.json)
- ✅ Все npm пакеты до последних версий

---

## 📋 Доступные команды

| Команда | Описание |
|---------|----------|
| `make update` | Обновить все зависимости (корневые + web) |
| `make update-web` | Обновить только web dashboard |
| `make update-check` | Проверить устаревшие пакеты (без обновления) |

---

## 🔍 Проверка обновлений

### Посмотреть какие пакеты устарели:

```bash
make update-check
```

**Вывод покажет:**
```
📦 Корневые зависимости:
Package      Current  Wanted  Latest
commander    11.1.0   11.1.0  12.0.0
puppeteer    21.5.0   21.9.0  22.0.0

🌐 Web dashboard:
Package      Current  Wanted  Latest
next         14.1.0   14.2.0  15.0.0
react        18.2.0   18.3.0  18.3.0
```

**Интерпретация:**
- **Current** - установленная версия
- **Wanted** - можно обновить без breaking changes
- **Latest** - последняя доступная версия

---

## 📦 Пошаговое обновление

### 1. Проверить что нужно обновить

```bash
make update-check
```

### 2. Обновить зависимости

```bash
make update
```

### 3. Проверить безопасность

```bash
make audit
```

### 4. Запустить тесты

```bash
make test
```

### 5. Проверить работу web dashboard

```bash
make web-dev
```

Откройте [http://localhost:3000](http://localhost:3000) и проверьте что всё работает.

---

## 🎯 Рекомендуемая последовательность

### Полное обновление с проверками:

```bash
# 1. Проверить что устарело
make update-check

# 2. Создать бэкап (опционально)
cp -r web/node_modules web/node_modules.backup

# 3. Обновить
make update

# 4. Проверить безопасность
make audit

# 5. Запустить линтер
make lint

# 6. Запустить тесты
make test

# 7. Проверить web dashboard
make web-dev
```

---

## 🔐 Безопасное обновление

### Для production проектов:

```bash
# 1. Создайте новую ветку
git checkout -b update-dependencies

# 2. Обновите зависимости
make update

# 3. Зафиксируйте изменения
git add package.json package-lock.json web/package.json web/package-lock.json
git commit -m "chore: update dependencies"

# 4. Запустите тесты
make test
make audit

# 5. Проверьте web dashboard
make web-dev

# 6. Если всё OK - сделайте PR
git push origin update-dependencies
```

---

## ⚠️ Что делать если что-то сломалось

### Проблема: После обновления ошибки

**Решение 1: Откат обновления**
```bash
# Вернуть package.json из git
git checkout package.json package-lock.json
git checkout web/package.json web/package-lock.json

# Переустановить старые версии
make install
make web-install
```

**Решение 2: Очистка и переустановка**
```bash
# Очистить всё
make web-clean
rm -rf node_modules package-lock.json

# Установить заново
make install
make web-install
```

**Решение 3: Обновить по частям**
```bash
# Только web dashboard
make update-web
make web-dev  # Проверить

# Если OK, обновить остальное
npm update
```

---

## 📊 Частота обновлений

### Рекомендуемый график:

| Тип | Частота | Команда |
|-----|---------|---------|
| **Проверка** | Еженедельно | `make update-check` |
| **Minor updates** | Ежемесячно | `make update` |
| **Security patches** | Немедленно | `make update && make audit` |
| **Major versions** | После тестирования | Вручную в package.json |

---

## 🚨 Критические обновления безопасности

### Если `npm audit` показывает уязвимости:

```bash
# Автоматическое исправление
cd web
npm audit fix

# Принудительное исправление (может вызвать breaking changes)
npm audit fix --force

# Вернуться в корень
cd ..

# Проверить что всё работает
make web-dev
```

---

## 🎓 Обновление конкретных пакетов

### Обновить Next.js:

```bash
cd web
npm install next@latest react@latest react-dom@latest
cd ..
make web-dev
```

### Обновить Supabase:

```bash
cd web
npm install @supabase/supabase-js@latest
cd ..
```

### Обновить Tailwind:

```bash
cd web
npm install tailwindcss@latest autoprefixer@latest postcss@latest
cd ..
```

---

## 📝 Changelog после обновления

### Проверьте что изменилось:

```bash
# Посмотреть изменения в package.json
git diff package.json web/package.json

# Посмотреть обновленные пакеты
npm list --depth=0
cd web && npm list --depth=0
```

---

## 🔄 Обновление из Git

### Получить последние изменения проекта:

```bash
# 1. Сохранить локальные изменения
git stash

# 2. Получить обновления
git pull origin cursor-1

# 3. Вернуть локальные изменения
git stash pop

# 4. Обновить зависимости
make update

# 5. Проверить
make web-dev
```

---

## 💡 Полезные команды

### Проверить версии:

```bash
# Node.js версия
node --version

# npm версия
npm --version

# Next.js версия
cd web && npm list next

# Все пакеты web dashboard
cd web && npm list --depth=0
```

### Очистка кэша:

```bash
# Очистить npm кэш
npm cache clean --force

# Очистить web dashboard
make web-clean

# Переустановить всё
make install
make web-install
```

---

## 🆘 Решение проблем

### Ошибка: "Cannot find module"

```bash
make web-clean
make web-install
```

### Ошибка: "peer dependency"

```bash
cd web
npm install --legacy-peer-deps
```

### Ошибка: TypeScript ошибки после обновления

```bash
cd web
rm -rf .next
npm run build
```

### Ошибка: "ERESOLVE unable to resolve dependency tree"

```bash
cd web
npm install --force
# или
npm install --legacy-peer-deps
```

---

## 📚 Дополнительные ресурсы

- [Next.js Upgrade Guide](https://nextjs.org/docs/upgrading)
- [React 18 Upgrade Guide](https://react.dev/blog/2022/03/08/react-18-upgrade-guide)
- [Supabase JS v2 Migration Guide](https://supabase.com/docs/reference/javascript/upgrade-guide)

---

## ✅ Чеклист обновления

Используйте этот чеклист при каждом обновлении:

- [ ] Создана резервная копия или git ветка
- [ ] Запущена проверка: `make update-check`
- [ ] Выполнено обновление: `make update`
- [ ] Проверена безопасность: `make audit`
- [ ] Запущен линтер: `make lint`
- [ ] Запущены тесты: `make test`
- [ ] Проверен web dashboard: `make web-dev`
- [ ] Проверена работа в браузере
- [ ] Создан commit с изменениями
- [ ] Обновлена документация (если нужно)

---

## 🎉 Готово!

После успешного обновления:

1. ✅ Зависимости обновлены
2. ✅ Проверки пройдены
3. ✅ Всё работает

**Следующее обновление**: Через месяц или при security alerts

---

**Быстрые команды:**
```bash
make update-check  # Проверить обновления
make update        # Обновить всё
make audit         # Проверить безопасность
make web-dev       # Проверить работу
```

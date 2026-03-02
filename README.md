# Aruna — Такси

PWA-приложение заказа такси. MVP без публикации в сторы.

## Запуск

```bash
# Web (PWA)
flutter run -d chrome

# Сборка для деплоя
flutter build web
```

## PWA

Собранное приложение в `build/web/` — полноценная PWA:
- Установка на главный экран (Add to Home Screen)
- Офлайн-кэш (service worker)
- Standalone-режим

**Деплой:** загрузите содержимое `build/web/` на любой хостинг (Vercel, Netlify, Firebase Hosting, nginx).

**API URL:** для production добавьте в `web/index.html`:
```html
<meta name="api-base-url" content="https://your-api.example.com">
```

## Документация API

См. `docs/API.md` (симлинк на taxi/docs).

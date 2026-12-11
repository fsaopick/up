# Итоговый проект VOLT

VOLT — каталог и заказ энергетических напитков. Серверная часть построена на PocketBase.

## Сущности

`app_users`, `brands`, `categories`, `ingredients`, `tags`, `drinks`, `warehouses`, `stock`, `loyalty_cards`, `orders`, `order_items`, `reviews`, `promotions`.

В схеме есть связи один к одному (`app_users` — `loyalty_cards`), один ко многим (`brands` — `drinks`, `orders` — `order_items`) и многие ко многим (`drinks` — `ingredients`, `drinks` — `tags`, `drinks` — `promotions`).

## Локальный запуск PocketBase

```bash
./pocketbase serve --origins=http://localhost:5555
```

Админ-панель: `http://127.0.0.1:8090/_/`.

Миграция `pb_migrations/1700000000_initial_volt.js` создаёт коллекции, правила доступа, тестовые записи и пользователей:

| Логин | Пароль | Роль |
|---|---|---|
| reader | Reader123! | Покупатель |
| manager | Manager123! | Менеджер |
| admin | Admin123! | Администратор |

## Деплой API

`Dockerfile` запускает PocketBase на порту Render, а `pb_hooks` сохраняет совместимые REST маршруты приложения. Для публикации Flutter используется:

```text
API_BASE_URL=https://up-123.onrender.com/api
```

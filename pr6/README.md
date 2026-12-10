# Практическая работа 6 — Volt: адаптивность, сборка и публикация

Продолжение ПР5 для каталога энергетических напитков.

## Запуск

Терминал 1:

```bash
cd /Users/andrey/Desktop/up
node mock-server.js --port 8080 --origin http://localhost:5555
```

Терминал 2:

```bash
cd /Users/andrey/Desktop/up/pr6
flutter pub get
flutter run -d chrome --web-port=5555 --dart-define=API_BASE_URL=http://localhost:8080/api
```

Релизная сборка:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://api.example.com/api
flutter build web --release --wasm --dart-define=API_BASE_URL=https://api.example.com/api
cp build/web/index.html build/web/404.html
cd build/web && python3 -m http.server 8000
```

Замер сборок на этой версии проекта:

| Вариант | Размер `build/web` |
|---|---:|
| `flutter build web --release` | около 30,9 МБ |
| `flutter build web --release --wasm` | около 33,4 МБ |

В release-режиме Flutter удаляет неиспользуемые иконки из шрифтов Material и Cupertino; это уменьшает шрифтовые файлы примерно на 99%.

## Тестовые аккаунты

| Логин | Пароль | Роль |
|---|---|---|
| `reader` | `Reader123!` | Покупатель |
| `librarian` | `Manager123!` | Менеджер |
| `admin` | `Admin123!` | Администратор |

## Реализовано

- вход, регистрация и выход;
- пароль с проверкой длины, цифры и специального символа;
- сохранение access/refresh токенов в `SharedPreferences`;
- автоматическое обновление access-токена после ответа 401;
- восстановление пользователя после перезагрузки;
- ограничение общей длительности сессии двумя часами;
- предупреждение за 30 секунд и выход после трёх минут бездействия;
- `Authorization: Bearer ...` для защищённых запросов;
- роли и уровни доступа в интерфейсе;
- защита маршрутов через `GoRouter.redirect`;
- возврат на исходный адрес после входа;
- отдельный экран отказа `/forbidden`;
- скрытие кнопки добавления для роли покупателя;
- панель администратора `/admin`;
- серверные ответы 401 и 403 преобразуются в понятные сообщения.
- клиентские проверки ролей продублированы серверной защитой API.
- адаптивная навигация: снизу на телефоне, сбоку на планшете;
- карточки на узком экране и таблицы с прокруткой на широком;
- отдельные состояния загрузки, пустого результата и ошибки с повтором;
- стартовая заставка до первого кадра Flutter;
- GitHub Actions для анализа, тестов, сборки и публикации GitHub Pages;
- widget-тесты и модульные тесты валидаторов и моделей.

Проверка:

```bash
flutter analyze
flutter test
flutter build web
```

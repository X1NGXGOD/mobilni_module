# Модульний контроль 2: Flutter Advanced

Проєкт для змістового модуля **Flutter Advanced** (практична частина). Містить усі чотири завдання з коментарями в коді та простим екраном демонстрації.

## Структура коду

| Завдання | Файл |
|----------|------|
| 1. SharedPreferences — `SettingsService` | `lib/settings_service.dart` |
| 2. SQLite CRUD — `TaskDatabase` | `lib/task_database.dart` |
| 3. REST — `PostApiClient`, `ApiException` | `lib/post_api_client.dart` |
| 4. `Calculator` + тести | `lib/calculator.dart`, `test/calculator_test.dart` |
| 4. `CalculatorWidget` + widget-тести | `lib/calculator_widget.dart`, `test/calculator_widget_test.dart` |
| Демо UI (запис екрану) | `lib/main.dart` |

## Залежності

- `shared_preferences`
- `sqflite`, `path`
- `http`

## Запуск

```bash
flutter pub get
flutter run
```

## Тести

```bash
flutter test
```

Очікується **8 тестів**: 6 unit (`Calculator`) + 2 widget (`CalculatorWidget`), згруповані через `group()`.

## Примітки для здачі

1. Експортуйте відповіді на тестові питання (частина 1) у **PDF або DOCX** і додайте туди ж код практичної часті або посилання на репозиторій.
2. Завантажте цей проєкт на **GitHub** (цей `README.md` уже є).
3. Зніміть **відео 5–10 хв** з поясненням: `flutter run` → покажіть перемикання теми/мови, задачі в SQLite, кнопку завантаження постів, калькулятор унизу.

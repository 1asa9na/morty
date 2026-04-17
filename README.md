# Rick and Morty

Flutter-приложение для просмотра персонажей Rick and Morty с поиском, сортировкой, избранным, переключением темы и локализацией.

## Требования

- Flutter SDK с Dart `^3.11.1`
- Android Studio / VS Code с установленным Flutter plugin
- Эмулятор или физическое устройство для запуска приложения

Проверить окружение:

```bash
flutter doctor
```

## Установка зависимостей

```bash
flutter pub get
```

## Генерация кода

В проекте используется `freezed`, поэтому после изменения `HomeState`, `HomeEvent` или других моделей с генерацией нужно пересобрать файлы:

```bash
dart run build_runner build --delete-conflicting-outputs
```

для локализаций:

```bash
dart run easy_localization:generate --source-dir ./assets/translations
dart run easy_localization:generate --source-dir ./assets/translations -o "locale_keys.g.dart" -f keys
```

## Запуск приложения

Список доступных устройств:

```bash
flutter devices
```

Запуск в debug-режиме:

```bash
flutter run
```

Запуск на конкретном устройстве:

```bash
flutter run -d <device-id>
```

## Тесты

Запуск всех тестов:

```bash
flutter test
```

Запуск только тестов `HomeBloc`:

```bash
flutter test test/features/home/presentation/bloc/home_bloc_test.dart
```

## Полезные команды

Проверка кода:

```bash
flutter analyze
```

Форматирование:

```bash
dart format lib test
```

## Структура

- `lib/core` — инфраструктура приложения, DI, роутинг, хранение и тема
- `lib/features/home` — экран персонажей, bloc, репозиторий и UI
- `assets/translations` — локализация
- `test` — unit- и widget-тесты

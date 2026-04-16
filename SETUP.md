# Инструкция по настройке проекта

## Шаги установки

1. **Установите зависимости Flutter:**
   ```bash
   flutter pub get
   ```

2. **Сгенерируйте код (freezed, json_serializable и т.д.):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   dart run flutter_native_splash:create
   dart run easy_localization:generate --source-dir ./assets/translations
   dart run easy_localization:generate --source-dir ./assets/translations -o "locale_keys.g.dart" -f keys
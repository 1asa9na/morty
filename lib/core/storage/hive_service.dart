import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const _settingsBoxName = 'settings';
  static const _cacheBoxName = 'cache';
  static const _localeCodeKey = 'locale_code';
  static const _themeModeKey = 'theme_mode';

  late final Box<dynamic> _settingsBox;
  late final Box<dynamic> _cacheBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _settingsBox = await _openBox(_settingsBoxName);
    _cacheBox = await _openBox(_cacheBoxName);
  }

  Locale? get savedLocale {
    final code = _settingsBox.get(_localeCodeKey) as String?;
    if (code == null || code.isEmpty) {
      return null;
    }
    return Locale(code);
  }

  Future<void> saveLocale(Locale locale) {
    return _settingsBox.put(_localeCodeKey, locale.languageCode);
  }

  ThemeMode get savedThemeMode {
    final rawValue = _settingsBox.get(_themeModeKey) as String?;
    return switch (rawValue) {
      'dark' => ThemeMode.dark,
      _ => ThemeMode.light,
    };
  }

  Future<void> saveThemeMode(ThemeMode themeMode) {
    return _settingsBox.put(
      _themeModeKey,
      themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  T? getCache<T>(String key) {
    return _cacheBox.get(key) as T?;
  }

  Future<void> putCache<T>(String key, T value) {
    return _cacheBox.put(key, value);
  }

  Future<Box<dynamic>> _openBox(String name) async {
    if (Hive.isBoxOpen(name)) {
      return Hive.box<dynamic>(name);
    }

    return Hive.openBox<dynamic>(name);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rickandmorty/core/storage/hive_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required HiveService hiveService})
    : _hiveService = hiveService,
      super(hiveService.savedThemeMode);

  final HiveService _hiveService;

  Future<void> setDarkMode(bool isDarkMode) async {
    final nextThemeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    if (state == nextThemeMode) {
      return;
    }

    emit(nextThemeMode);
    await _hiveService.saveThemeMode(nextThemeMode);
  }
}

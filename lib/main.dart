import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rickandmorty/app.dart';
import 'package:rickandmorty/core/di/injection.dart';
import 'package:rickandmorty/core/storage/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final hiveService = HiveService();
  await hiveService.init();
  await configureDependencies(hiveService: hiveService);

  runApp(
    EasyLocalization(
      supportedLocales: RickAndMortyApp.supportedLocales,
      fallbackLocale: RickAndMortyApp.fallbackLocale,
      startLocale: hiveService.savedLocale,
      path: 'assets/translations',
      child: const RickAndMortyApp(),
    ),
  );
}

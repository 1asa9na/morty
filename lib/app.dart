import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rickandmorty/core/di/injection.dart';

class RickAndMortyApp extends StatelessWidget {
  const RickAndMortyApp({super.key});

  static const supportedLocales = <Locale>[Locale('en'), Locale('ru')];

  static const fallbackLocale = Locale('en');

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'app.title'.tr(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      routerConfig: getIt<GoRouter>(),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rickandmorty/app.dart';
import 'package:rickandmorty/core/di/injection.dart';
import 'package:rickandmorty/core/storage/hive_service.dart';
import 'package:rickandmorty/core/theme/theme_cubit.dart';
import 'package:rickandmorty/features/home/presentation/bloc/home_bloc.dart';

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
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
          BlocProvider(
            create: (context) =>
                getIt<HomeBloc>()..add(const HomeEvent.started()),
          ),
        ],
        child: const RickAndMortyApp(),
      ),
    ),
  );
}

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:rickandmorty/core/network/api_client.dart';
import 'package:rickandmorty/core/router/app_router.dart';
import 'package:rickandmorty/core/storage/hive_service.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies({required HiveService hiveService}) async {
  if (!getIt.isRegistered<HiveService>()) {
    getIt.registerSingleton<HiveService>(hiveService);
  }

  if (!getIt.isRegistered<Dio>()) {
    getIt.registerLazySingleton<Dio>(
      () => Dio(
        BaseOptions(
          baseUrl: 'https://rickandmortyapi.com/api',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ),
    );
  }

  if (!getIt.isRegistered<ApiClient>()) {
    getIt.registerLazySingleton<ApiClient>(() => ApiClient(getIt<Dio>()));
  }

  if (!getIt.isRegistered<AppRouter>()) {
    getIt.registerLazySingleton<AppRouter>(AppRouter.new);
  }

  if (!getIt.isRegistered<GoRouter>()) {
    getIt.registerLazySingleton<GoRouter>(() => getIt<AppRouter>().router);
  }
}

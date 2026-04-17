import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:rickandmorty/core/cache/app_image_cache_manager.dart';
import 'package:rickandmorty/core/network/api_client.dart';
import 'package:rickandmorty/core/router/app_router.dart';
import 'package:rickandmorty/core/storage/hive_service.dart';
import 'package:rickandmorty/core/theme/theme_cubit.dart';
import 'package:rickandmorty/features/home/data/datasources/home_local_data_source.dart';
import 'package:rickandmorty/features/home/data/datasources/home_remote_data_source.dart';
import 'package:rickandmorty/features/home/data/home_repository.dart';
import 'package:rickandmorty/features/home/presentation/bloc/home_bloc.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies({required HiveService hiveService}) async {
  if (!getIt.isRegistered<HiveService>()) {
    getIt.registerSingleton<HiveService>(hiveService);
  }

  if (!getIt.isRegistered<ApiClient>()) {
    getIt.registerLazySingleton<ApiClient>(ApiClient.new);
  }

  if (!getIt.isRegistered<AppImageCacheManager>()) {
    getIt.registerLazySingleton<AppImageCacheManager>(AppImageCacheManager.new);
  }

  if (!getIt.isRegistered<Dio>()) {
    getIt.registerLazySingleton<Dio>(() {
      final dio = Dio(
        BaseOptions(
          baseUrl: ApiClient.baseUrl,
          responseType: ResponseType.json,
          headers: <String, dynamic>{
            Headers.acceptHeader: Headers.jsonContentType,
          },
          sendTimeout: const Duration(seconds: 10),
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      dio.interceptors.add(getIt<ApiClient>());

      if (kDebugMode) {
        dio.interceptors.add(
          LogInterceptor(requestBody: true, responseBody: false),
        );
      }

      return dio;
    });
  }

  if (!getIt.isRegistered<HomeRemoteDataSource>()) {
    getIt.registerLazySingleton<HomeRemoteDataSource>(
      () => HomeRemoteDataSource(dio: getIt<Dio>()),
    );
  }

  if (!getIt.isRegistered<HomeLocalDataSource>()) {
    getIt.registerLazySingleton<HomeLocalDataSource>(
      () => HomeLocalDataSource(hiveService: getIt<HiveService>()),
    );
  }

  if (!getIt.isRegistered<HomeRepository>()) {
    getIt.registerLazySingleton<HomeRepository>(
      () => HomeRepository(
        remoteDataSource: getIt<HomeRemoteDataSource>(),
        localDataSource: getIt<HomeLocalDataSource>(),
      ),
    );
  }

  if (!getIt.isRegistered<HomeBloc>()) {
    getIt.registerFactory<HomeBloc>(
      () => HomeBloc(repository: getIt<HomeRepository>()),
    );
  }

  if (!getIt.isRegistered<ThemeCubit>()) {
    getIt.registerLazySingleton<ThemeCubit>(
      () => ThemeCubit(hiveService: getIt<HiveService>()),
    );
  }

  if (!getIt.isRegistered<AppRouter>()) {
    getIt.registerLazySingleton<AppRouter>(AppRouter.new);
  }

  if (!getIt.isRegistered<GoRouter>()) {
    getIt.registerLazySingleton<GoRouter>(() => getIt<AppRouter>().router);
  }
}

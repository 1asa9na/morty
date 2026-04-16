import 'package:dio/dio.dart';
import 'package:rickandmorty/core/network/api_client.dart';
import 'package:rickandmorty/features/home/domain/entities/character.dart';

class HomeRemoteDataSource {
  HomeRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<HomeRemoteCharactersPage> fetchCharactersPage({
    required int page,
    String? name,
  }) async {
    try {
      final normalizedName = name?.trim();
      final response = await _dio.get<Map<String, dynamic>>(
        '/character',
        queryParameters: <String, dynamic>{
          'page': page,
          if (normalizedName != null && normalizedName.isNotEmpty)
            'name': normalizedName,
        },
      );
      final data = response.data;

      if (data == null) {
        throw const ApiException(message: 'Characters payload is empty.');
      }

      final info = Map<String, dynamic>.from(
        data['info'] as Map? ?? const <String, dynamic>{},
      );
      final results = data['results'] as List<dynamic>? ?? const <dynamic>[];

      return HomeRemoteCharactersPage(
        characters: results
            .map(
              (item) =>
                  Character.fromJson(Map<String, dynamic>.from(item as Map)),
            )
            .toList(growable: false),
        hasMore: info['next'] != null,
        nextPage: _readNextPage(info['next'] as String?),
      );
    } on DioException catch (error) {
      final mappedError = error.error;
      if (mappedError is ApiException && mappedError.statusCode == 404) {
        return const HomeRemoteCharactersPage(
          characters: <Character>[],
          hasMore: false,
          nextPage: null,
        );
      }

      if (mappedError is ApiException) {
        throw mappedError;
      }

      rethrow;
    }
  }

  int? _readNextPage(String? nextPageUrl) {
    if (nextPageUrl == null || nextPageUrl.isEmpty) {
      return null;
    }

    final page = Uri.parse(nextPageUrl).queryParameters['page'];
    return int.tryParse(page ?? '');
  }
}

class HomeRemoteCharactersPage {
  const HomeRemoteCharactersPage({
    required this.characters,
    required this.hasMore,
    required this.nextPage,
  });

  final List<Character> characters;
  final bool hasMore;
  final int? nextPage;
}

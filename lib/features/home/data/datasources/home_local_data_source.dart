import 'package:rickandmorty/core/storage/hive_service.dart';
import 'package:rickandmorty/features/home/domain/entities/character.dart';

class HomeLocalDataSource {
  HomeLocalDataSource({required HiveService hiveService})
    : _hiveService = hiveService;

  static const _favoritesCacheKey = 'favorite_characters';

  final HiveService _hiveService;

  List<Character> readFavorites() {
    final cachedFavorites = _hiveService.getCache<List<dynamic>>(
      _favoritesCacheKey,
    );
    if (cachedFavorites == null) {
      return const <Character>[];
    }

    return cachedFavorites
        .whereType<Map>()
        .map((item) => Character.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  Future<void> cacheCharacters(List<Character> characters) async {
    for (final character in characters) {
      await _hiveService.putCache<Map<String, dynamic>>(
        'character_${character.id}',
        character.toJson(),
      );
    }
  }

  Future<void> saveFavorites(List<Character> favorites) {
    return _hiveService.putCache<List<Map<String, dynamic>>>(
      _favoritesCacheKey,
      favorites.map((character) => character.toJson()).toList(growable: false),
    );
  }
}

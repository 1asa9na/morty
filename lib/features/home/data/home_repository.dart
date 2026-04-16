import 'package:rickandmorty/features/home/data/datasources/home_local_data_source.dart';
import 'package:rickandmorty/features/home/data/datasources/home_remote_data_source.dart';
import 'package:rickandmorty/features/home/domain/entities/character.dart';

class HomeRepository {
  HomeRepository({
    required HomeRemoteDataSource remoteDataSource,
    required HomeLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final HomeRemoteDataSource _remoteDataSource;
  final HomeLocalDataSource _localDataSource;

  List<Character> readFavorites() => _localDataSource.readFavorites();

  Future<CharactersPageData> getCharactersPage({
    required int page,
    String? name,
  }) async {
    final response = await _remoteDataSource.fetchCharactersPage(
      page: page,
      name: name,
    );

    await _localDataSource.cacheCharacters(response.characters);

    return CharactersPageData(
      characters: response.characters,
      hasMore: response.hasMore,
      nextPage: response.nextPage,
    );
  }

  Future<void> persistFavorites(List<Character> favorites) async {
    await _localDataSource.saveFavorites(favorites);
    await _localDataSource.cacheCharacters(favorites);
  }
}

class CharactersPageData {
  const CharactersPageData({
    required this.characters,
    required this.hasMore,
    required this.nextPage,
  });

  final List<Character> characters;
  final bool hasMore;
  final int? nextPage;
}

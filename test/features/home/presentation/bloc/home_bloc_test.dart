import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rickandmorty/core/storage/hive_service.dart';
import 'package:rickandmorty/features/home/data/datasources/home_local_data_source.dart';
import 'package:rickandmorty/features/home/data/datasources/home_remote_data_source.dart';
import 'package:rickandmorty/features/home/data/home_repository.dart';
import 'package:rickandmorty/features/home/domain/entities/character.dart';
import 'package:rickandmorty/features/home/presentation/bloc/home_bloc.dart';

void main() {
  group('HomeBloc', () {
    test('initializes state with favorites from repository', () async {
      final repository = FakeHomeRepository(initialFavorites: <Character>[rick]);
      final bloc = HomeBloc(repository: repository);

      expect(bloc.state.favorites, <Character>[rick]);
      expect(bloc.state.favoriteIds, <int>{rick.id});
      expect(repository.readFavoritesCalls, 1);

      await bloc.close();
    });

    test('loads first page on started', () async {
      final repository = FakeHomeRepository()
        ..enqueuePage(
          const CharactersPageData(
            characters: <Character>[rick, morty],
            hasMore: true,
            nextPage: 2,
          ),
        );
      final bloc = HomeBloc(repository: repository);
      addTearDown(bloc.close);

      final states = await recordStates(bloc, () async {
        bloc.add(const HomeEvent.started());
      });

      expect(states, hasLength(2));
      expect(states.first.isInitialLoading, isTrue);
      expect(states.first.characters, isEmpty);
      expect(states.last.isInitialLoading, isFalse);
      expect(states.last.characters, <Character>[rick, morty]);
      expect(states.last.nextPage, 2);
      expect(states.last.hasMore, isTrue);
      expect(repository.requests.single.page, 1);
      expect(repository.requests.single.name, '');
    });

    test('searches by trimmed name and replaces current list', () async {
      final repository = FakeHomeRepository()
        ..enqueuePage(
          const CharactersPageData(
            characters: <Character>[rick, morty],
            hasMore: true,
            nextPage: 2,
          ),
        );
      final bloc = HomeBloc(repository: repository);
      addTearDown(bloc.close);

      await recordStates(bloc, () async {
        bloc.add(const HomeEvent.started());
      });

      repository.enqueuePage(
        const CharactersPageData(
          characters: <Character>[beth],
          hasMore: false,
          nextPage: null,
        ),
      );

      final states = await recordStates(bloc, () async {
        bloc.add(const HomeEvent.searchQueryChanged('  Beth  '));
      });

      expect(states, hasLength(2));
      expect(states.first.isInitialLoading, isTrue);
      expect(states.first.searchQuery, 'Beth');
      expect(states.last.characters, <Character>[beth]);
      expect(states.last.searchQuery, 'Beth');
      expect(states.last.hasMore, isFalse);
      expect(repository.requests.last.page, 1);
      expect(repository.requests.last.name, 'Beth');
    });

    test('refreshes current search query', () async {
      final repository = FakeHomeRepository()
        ..enqueuePage(
          const CharactersPageData(
            characters: <Character>[beth],
            hasMore: false,
            nextPage: null,
          ),
        );
      final bloc = HomeBloc(repository: repository);
      addTearDown(bloc.close);

      await recordStates(bloc, () async {
        bloc.add(const HomeEvent.searchQueryChanged('Beth'));
      });

      repository.enqueuePage(
        const CharactersPageData(
          characters: <Character>[summer],
          hasMore: false,
          nextPage: null,
        ),
      );

      final states = await recordStates(bloc, () async {
        bloc.add(const HomeEvent.refreshed());
      });

      expect(states, hasLength(2));
      expect(states.first.isRefreshing, isTrue);
      expect(states.first.searchQuery, 'Beth');
      expect(states.last.isRefreshing, isFalse);
      expect(states.last.characters, <Character>[summer]);
      expect(repository.requests.last.page, 1);
      expect(repository.requests.last.name, 'Beth');
    });

    test('appends next page when load more succeeds', () async {
      final repository = FakeHomeRepository()
        ..enqueuePage(
          const CharactersPageData(
            characters: <Character>[rick, morty],
            hasMore: true,
            nextPage: 2,
          ),
        );
      final bloc = HomeBloc(repository: repository);
      addTearDown(bloc.close);

      await recordStates(bloc, () async {
        bloc.add(const HomeEvent.started());
      });

      repository.enqueuePage(
        const CharactersPageData(
          characters: <Character>[beth, summer],
          hasMore: false,
          nextPage: null,
        ),
      );

      final states = await recordStates(bloc, () async {
        bloc.add(const HomeEvent.loadMoreRequested());
      });

      expect(states, hasLength(2));
      expect(states.first.isLoadingMore, isTrue);
      expect(states.first.characters, <Character>[rick, morty]);
      expect(states.last.isLoadingMore, isFalse);
      expect(
        states.last.characters,
        <Character>[rick, morty, beth, summer],
      );
      expect(states.last.hasMore, isFalse);
      expect(repository.requests.last.page, 2);
      expect(repository.requests.last.name, '');
    });

    test('keeps existing list and sets pagination error on load more failure', () async {
      final repository = FakeHomeRepository()
        ..enqueuePage(
          const CharactersPageData(
            characters: <Character>[rick, morty],
            hasMore: true,
            nextPage: 2,
          ),
        );
      final bloc = HomeBloc(repository: repository);
      addTearDown(bloc.close);

      await recordStates(bloc, () async {
        bloc.add(const HomeEvent.started());
      });

      repository.pageError = Exception('load more failed');

      final states = await recordStates(bloc, () async {
        bloc.add(const HomeEvent.loadMoreRequested());
      });

      expect(states, hasLength(2));
      expect(states.first.isLoadingMore, isTrue);
      expect(states.last.isLoadingMore, isFalse);
      expect(states.last.characters, <Character>[rick, morty]);
      expect(states.last.errorMessage, isNull);
      expect(states.last.paginationErrorMessage, 'Exception: load more failed');
    });

    test('adds favorite and persists updated list', () async {
      final repository = FakeHomeRepository();
      final bloc = HomeBloc(repository: repository);
      addTearDown(bloc.close);

      final states = await recordStates(bloc, () async {
        bloc.add(const HomeEvent.favoriteToggled(rick));
      });

      expect(states, hasLength(1));
      expect(states.single.favorites, <Character>[rick]);
      expect(states.single.favoriteIds, <int>{rick.id});
      expect(repository.persistedFavorites, hasLength(1));
      expect(repository.persistedFavorites.single, <Character>[rick]);
    });

    test('rolls back favorite change when persisting fails', () async {
      final repository = FakeHomeRepository(initialFavorites: <Character>[morty])
        ..persistError = Exception('save failed');
      final bloc = HomeBloc(repository: repository);
      addTearDown(bloc.close);

      final states = await recordStates(bloc, () async {
        bloc.add(const HomeEvent.favoriteToggled(rick));
      });

      expect(states, hasLength(2));
      expect(states.first.favorites, <Character>[rick, morty]);
      expect(states.last.favorites, <Character>[morty]);
      expect(states.last.favoriteIds, <int>{morty.id});
      expect(states.last.errorMessage, 'Exception: save failed');
      expect(states.last.paginationErrorMessage, isNull);
      expect(repository.persistedFavorites.single, <Character>[rick, morty]);
    });
  });
}

Future<List<HomeState>> recordStates(
  HomeBloc bloc,
  Future<void> Function() action,
) async {
  final states = <HomeState>[];
  final subscription = bloc.stream.listen(states.add);

  await action();
  await flushAsyncWork();
  await subscription.cancel();

  return states;
}

Future<void> flushAsyncWork([int iterations = 10]) async {
  for (var index = 0; index < iterations; index++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class FakeHomeRepository extends HomeRepository {
  FakeHomeRepository({this.initialFavorites = const <Character>[]})
    : super(
        remoteDataSource: HomeRemoteDataSource(dio: Dio()),
        localDataSource: HomeLocalDataSource(hiveService: _FakeHiveService()),
      );

  final List<Character> initialFavorites;
  final List<GetCharactersRequest> requests = <GetCharactersRequest>[];
  final List<List<Character>> persistedFavorites = <List<Character>>[];
  final List<CharactersPageData> _queuedPages = <CharactersPageData>[];

  Object? pageError;
  Object? persistError;
  int readFavoritesCalls = 0;

  void enqueuePage(CharactersPageData response) {
    _queuedPages.add(response);
  }

  @override
  List<Character> readFavorites() {
    readFavoritesCalls++;
    return List<Character>.from(initialFavorites);
  }

  @override
  Future<CharactersPageData> getCharactersPage({
    required int page,
    String? name,
  }) async {
    requests.add(GetCharactersRequest(page: page, name: name ?? ''));

    if (pageError != null) {
      final error = pageError!;
      pageError = null;
      throw error;
    }

    if (_queuedPages.isEmpty) {
      throw StateError('No queued page response for request $page/$name');
    }

    return _queuedPages.removeAt(0);
  }

  @override
  Future<void> persistFavorites(List<Character> favorites) async {
    persistedFavorites.add(List<Character>.from(favorites));

    if (persistError != null) {
      final error = persistError!;
      persistError = null;
      throw error;
    }
  }
}

class GetCharactersRequest {
  const GetCharactersRequest({required this.page, required this.name});

  final int page;
  final String name;
}

class _FakeHiveService extends HiveService {}

const Character rick = Character(
  id: 1,
  name: 'Rick Sanchez',
  status: 'Alive',
  species: 'Human',
  gender: 'Male',
  type: '',
  origin: 'Earth',
  location: 'Citadel of Ricks',
  image: 'rick.png',
  episodes: 51,
);

const Character morty = Character(
  id: 2,
  name: 'Morty Smith',
  status: 'Alive',
  species: 'Human',
  gender: 'Male',
  type: '',
  origin: 'Earth',
  location: 'Earth',
  image: 'morty.png',
  episodes: 41,
);

const Character beth = Character(
  id: 4,
  name: 'Beth Smith',
  status: 'Alive',
  species: 'Human',
  gender: 'Female',
  type: '',
  origin: 'Earth',
  location: 'Earth',
  image: 'beth.png',
  episodes: 30,
);

const Character summer = Character(
  id: 3,
  name: 'Summer Smith',
  status: 'Alive',
  species: 'Human',
  gender: 'Female',
  type: '',
  origin: 'Earth',
  location: 'Earth',
  image: 'summer.png',
  episodes: 37,
);

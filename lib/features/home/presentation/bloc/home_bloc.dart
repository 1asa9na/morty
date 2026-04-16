import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rickandmorty/features/home/data/home_repository.dart';
import 'package:rickandmorty/features/home/domain/entities/character.dart';

part 'home_bloc.freezed.dart';
part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required HomeRepository repository})
    : _repository = repository,
      super(_initialState(repository)) {
    on<_Started>(_onStarted);
    on<_Refreshed>(_onRefreshed);
    on<_SearchQueryChanged>(_onSearchQueryChanged);
    on<_LoadMoreRequested>(_onLoadMoreRequested);
    on<_FavoriteToggled>(_onFavoriteToggled);
  }

  final HomeRepository _repository;
  int _requestSequence = 0;

  static HomeState _initialState(HomeRepository repository) {
    final favorites = repository.readFavorites();

    return HomeState(
      favorites: favorites,
      favoriteIds: favorites.map((character) => character.id).toSet(),
    );
  }

  Future<void> _onStarted(_Started event, Emitter<HomeState> emit) async {
    if (!event.forceReload &&
        (state.isInitialLoading ||
            state.isRefreshing ||
            state.isLoadingMore ||
            state.characters.isNotEmpty)) {
      return;
    }

    await _loadCharacters(
      emit,
      page: 1,
      resetCharacters: true,
      isInitialLoad: true,
    );
  }

  Future<void> _onRefreshed(_Refreshed event, Emitter<HomeState> emit) async {
    if (state.isInitialLoading || state.isRefreshing || state.isLoadingMore) {
      return;
    }

    await _loadCharacters(
      emit,
      page: 1,
      resetCharacters: true,
      isRefresh: true,
    );
  }

  Future<void> _onSearchQueryChanged(
    _SearchQueryChanged event,
    Emitter<HomeState> emit,
  ) async {
    final normalizedQuery = event.query.trim();
    if (normalizedQuery == state.searchQuery &&
        (state.characters.isNotEmpty || state.errorMessage == null)) {
      return;
    }

    await _loadCharacters(
      emit,
      page: 1,
      resetCharacters: true,
      isInitialLoad: true,
      searchQuery: normalizedQuery,
    );
  }

  Future<void> _onLoadMoreRequested(
    _LoadMoreRequested event,
    Emitter<HomeState> emit,
  ) async {
    if (state.isInitialLoading ||
        state.isRefreshing ||
        state.isLoadingMore ||
        !state.hasMore ||
        state.characters.isEmpty) {
      return;
    }

    await _loadCharacters(emit, page: state.nextPage, isLoadMore: true);
  }

  Future<void> _onFavoriteToggled(
    _FavoriteToggled event,
    Emitter<HomeState> emit,
  ) async {
    final previousState = state;
    final updatedFavorites = List<Character>.from(state.favorites);
    final index = updatedFavorites.indexWhere(
      (item) => item.id == event.character.id,
    );

    if (index >= 0) {
      updatedFavorites.removeAt(index);
    } else {
      updatedFavorites.insert(0, event.character);
    }

    emit(
      state.copyWith(
        favorites: updatedFavorites,
        favoriteIds: _favoriteIdsOf(updatedFavorites),
      ),
    );

    try {
      await _repository.persistFavorites(updatedFavorites);
    } catch (error) {
      emit(
        previousState.copyWith(
          errorMessage: previousState.characters.isEmpty ? '$error' : null,
          paginationErrorMessage: previousState.characters.isEmpty
              ? null
              : '$error',
        ),
      );
    }
  }

  Future<void> _loadCharacters(
    Emitter<HomeState> emit, {
    required int page,
    bool resetCharacters = false,
    bool isInitialLoad = false,
    bool isRefresh = false,
    bool isLoadMore = false,
    String? searchQuery,
  }) async {
    final previousState = state;
    final activeSearchQuery = searchQuery ?? previousState.searchQuery;
    final requestSequence = ++_requestSequence;

    emit(
      previousState.copyWith(
        searchQuery: activeSearchQuery,
        isInitialLoading: isInitialLoad,
        isRefreshing: isRefresh,
        isLoadingMore: isLoadMore,
        errorMessage: resetCharacters ? null : previousState.errorMessage,
        paginationErrorMessage: null,
        hasMore: resetCharacters ? true : previousState.hasMore,
        nextPage: resetCharacters ? 1 : previousState.nextPage,
      ),
    );

    try {
      final response = await _repository.getCharactersPage(
        page: page,
        name: activeSearchQuery,
      );
      if (requestSequence != _requestSequence) {
        return;
      }

      final latestState = state;
      final syncResult = _syncFavorites(
        currentFavorites: latestState.favorites,
        characters: response.characters,
      );

      if (syncResult.changed) {
        await _repository.persistFavorites(syncResult.favorites);
        if (requestSequence != _requestSequence) {
          return;
        }
      }

      emit(
        latestState.copyWith(
          characters: resetCharacters
              ? response.characters
              : <Character>[
                  ...latestState.characters,
                  ...response.characters,
                ],
          favorites: syncResult.favorites,
          favoriteIds: _favoriteIdsOf(syncResult.favorites),
          searchQuery: activeSearchQuery,
          nextPage: response.nextPage ?? page + 1,
          hasMore: response.hasMore,
          isInitialLoading: false,
          isRefreshing: false,
          isLoadingMore: false,
          errorMessage: null,
          paginationErrorMessage: null,
        ),
      );
    } catch (error) {
      if (requestSequence != _requestSequence) {
        return;
      }

      final latestState = state;
      emit(
        latestState.copyWith(
          searchQuery: activeSearchQuery,
          isInitialLoading: false,
          isRefreshing: false,
          isLoadingMore: false,
          errorMessage: latestState.characters.isEmpty
              ? '$error'
              : latestState.errorMessage,
          paginationErrorMessage: latestState.characters.isEmpty
              ? null
              : '$error',
        ),
      );
    }
  }

  _FavoritesSyncResult _syncFavorites({
    required List<Character> currentFavorites,
    required List<Character> characters,
  }) {
    if (currentFavorites.isEmpty) {
      return const _FavoritesSyncResult(
        favorites: <Character>[],
        changed: false,
      );
    }

    final charactersById = <int, Character>{
      for (final character in characters) character.id: character,
    };
    final updatedFavorites = List<Character>.from(currentFavorites);
    var changed = false;

    for (var index = 0; index < updatedFavorites.length; index++) {
      final updatedCharacter = charactersById[updatedFavorites[index].id];
      if (updatedCharacter != null) {
        updatedFavorites[index] = updatedCharacter;
        changed = true;
      }
    }

    return _FavoritesSyncResult(favorites: updatedFavorites, changed: changed);
  }

  Set<int> _favoriteIdsOf(List<Character> favorites) {
    return favorites.map((character) => character.id).toSet();
  }
}

class _FavoritesSyncResult {
  const _FavoritesSyncResult({required this.favorites, required this.changed});

  final List<Character> favorites;
  final bool changed;
}

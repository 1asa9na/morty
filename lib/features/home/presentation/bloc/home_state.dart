part of 'home_bloc.dart';

@freezed
sealed class HomeState with _$HomeState {
  const factory HomeState({
    @Default(<Character>[]) List<Character> characters,
    @Default(<Character>[]) List<Character> favorites,
    @Default(<int>{}) Set<int> favoriteIds,
    @Default('') String searchQuery,
    @Default(1) int nextPage,
    @Default(true) bool hasMore,
    @Default(false) bool isInitialLoading,
    @Default(false) bool isRefreshing,
    @Default(false) bool isLoadingMore,
    String? errorMessage,
    String? paginationErrorMessage,
  }) = _HomeState;
}

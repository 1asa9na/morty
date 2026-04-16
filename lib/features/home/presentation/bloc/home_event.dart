part of 'home_bloc.dart';

@freezed
sealed class HomeEvent with _$HomeEvent {
  const factory HomeEvent.started({@Default(false) bool forceReload}) =
      _Started;
  const factory HomeEvent.refreshed() = _Refreshed;
  const factory HomeEvent.searchQueryChanged(String query) = _SearchQueryChanged;
  const factory HomeEvent.loadMoreRequested() = _LoadMoreRequested;
  const factory HomeEvent.favoriteToggled(Character character) =
      _FavoriteToggled;
}

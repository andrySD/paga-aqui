part of 'favorites_bloc.dart';

@freezed
class FavoritesEvent with _$FavoritesEvent {
  const factory FavoritesEvent.authChanged({String? userId}) =
      _FavoritesEventAuthChanged;
  const factory FavoritesEvent.syncRequested() = _FavoritesEventSyncRequested;
  const factory FavoritesEvent.refreshRequested() =
      _FavoritesEventRefreshRequested;
  const factory FavoritesEvent.toggleRequested({required String placeId}) =
      _FavoritesEventToggleRequested;
  const factory FavoritesEvent.toggleHandled() = _FavoritesEventToggleHandled;
  const factory FavoritesEvent.placesCacheChanged() =
      _FavoritesEventPlacesCacheChanged;
}

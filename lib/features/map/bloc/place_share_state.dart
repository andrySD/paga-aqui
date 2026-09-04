part of 'place_share_cubit.dart';

@freezed
abstract class PlaceShareState with _$PlaceShareState {
  const factory PlaceShareState({
    @Default(false) bool isSharing,
    @Default(false) bool shareFailure,
  }) = _PlaceShareState;
}

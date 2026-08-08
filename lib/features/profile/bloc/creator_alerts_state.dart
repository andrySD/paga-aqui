part of 'creator_alerts_cubit.dart';

@freezed
abstract class CreatorAlertsState with _$CreatorAlertsState {
  const factory CreatorAlertsState({
    String? userId,
    @Default(false) bool hasAttention,
  }) = _CreatorAlertsState;
}

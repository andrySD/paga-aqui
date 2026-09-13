part of 'connection_error_retry_cubit.dart';

@freezed
abstract class ConnectionErrorRetryState with _$ConnectionErrorRetryState {
  const factory ConnectionErrorRetryState({@Default(false) bool isBusy}) =
      _ConnectionErrorRetryState;
}

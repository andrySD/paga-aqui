import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'connection_error_retry_cubit.freezed.dart';
part 'connection_error_retry_state.dart';

/// Button-only busy flag for the connection / no-access retry action.
class ConnectionErrorRetryCubit extends Cubit<ConnectionErrorRetryState> {
  ConnectionErrorRetryCubit() : super(const ConnectionErrorRetryState());

  Future<void> retry(Future<void> Function() action) async {
    if (state.isBusy) return;
    emit(state.copyWith(isBusy: true));
    try {
      await action();
    } catch (_) {
      // The retry action owns the visible failure; keep this screen.
    } finally {
      if (!isClosed) emit(state.copyWith(isBusy: false));
    }
  }
}

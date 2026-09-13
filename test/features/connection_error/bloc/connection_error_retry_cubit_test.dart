import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/features/connection_error/bloc/connection_error_retry_cubit.dart';

void main() {
  test('retry ignores a second tap while the first action is in flight', () async {
    final cubit = ConnectionErrorRetryCubit();
    final first = Completer<void>();
    var calls = 0;

    final pending = cubit.retry(() async {
      calls++;
      await first.future;
    });
    expect(cubit.state.isBusy, isTrue);

    await cubit.retry(() async {
      calls++;
    });
    expect(calls, 1);
    expect(cubit.state.isBusy, isTrue);

    first.complete();
    await pending;
    expect(calls, 1);
    expect(cubit.state.isBusy, isFalse);
    await cubit.close();
  });

  test('retry clears busy after the action throws', () async {
    final cubit = ConnectionErrorRetryCubit();

    await cubit.retry(() async {
      throw StateError('retry failed');
    });
    expect(cubit.state.isBusy, isFalse);
    await cubit.close();
  });
}

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/repositories/app_config/app_config_repository.dart';
import 'package:paga_aqui/features/app/startup/maintenance_gate_notifier.dart';

class _FakeAppConfigRepository implements AppConfigRepository {
  _FakeAppConfigRepository({
    this.maintenanceMode = false,
    this.error,
    this.responseDelay = Duration.zero,
  });

  bool maintenanceMode;
  Object? error;
  Duration responseDelay;

  @override
  Future<bool> fetchMaintenanceMode() async {
    if (responseDelay > Duration.zero) {
      await Future<void>.delayed(responseDelay);
    }
    if (error != null) throw error!;
    return maintenanceMode;
  }
}

void main() {
  test('refresh disables maintenance when flag is false', () async {
    final notifier = MaintenanceGateNotifier(
      _FakeAppConfigRepository(maintenanceMode: false),
    );

    await notifier.refresh();

    expect(notifier.status, MaintenanceGateStatus.disabled);
  });

  test('refresh enables maintenance when flag is true', () async {
    final notifier = MaintenanceGateNotifier(
      _FakeAppConfigRepository(maintenanceMode: true),
    );

    await notifier.refresh();

    expect(notifier.status, MaintenanceGateStatus.enabled);
  });

  test('refresh fails closed on non-network repository error', () async {
    final notifier = MaintenanceGateNotifier(
      _FakeAppConfigRepository(error: StateError('boom')),
    );

    await notifier.refresh();

    expect(notifier.status, MaintenanceGateStatus.enabled);
  });

  test('refresh marks unreachable on network error', () async {
    final notifier = MaintenanceGateNotifier(
      _FakeAppConfigRepository(
        error: const SocketException('failed host lookup'),
      ),
    );

    await notifier.refresh();

    expect(notifier.status, MaintenanceGateStatus.unreachable);
  });

  test('refresh marks unreachable on timeout', () async {
    final notifier = MaintenanceGateNotifier(
      _FakeAppConfigRepository(responseDelay: const Duration(milliseconds: 20)),
      fetchTimeout: const Duration(milliseconds: 1),
    );

    await notifier.refresh();

    expect(notifier.status, MaintenanceGateStatus.unreachable);
  });

  test('retry after unreachable can resolve to disabled', () async {
    final repository = _FakeAppConfigRepository(
      error: const SocketException('failed host lookup'),
    );
    final notifier = MaintenanceGateNotifier(repository);

    await notifier.refresh();
    expect(notifier.status, MaintenanceGateStatus.unreachable);

    repository.error = null;
    await notifier.refresh();

    expect(notifier.status, MaintenanceGateStatus.disabled);
  });

  test('second refresh does not race while one is in flight', () async {
    final completer = Completer<bool>();
    final repository = _CompleterAppConfigRepository(completer);
    final notifier = MaintenanceGateNotifier(repository);

    final first = notifier.refresh();
    final second = notifier.refresh();

    expect(notifier.status, MaintenanceGateStatus.pending);
    expect(repository.calls, 1);

    completer.complete(false);
    await Future.wait([first, second]);

    expect(repository.calls, 1);
    expect(notifier.status, MaintenanceGateStatus.disabled);
  });

  test(
    'resume refresh can keep disabled state without re-entering pending',
    () async {
      final repository = _FakeAppConfigRepository(maintenanceMode: false);
      final notifier = MaintenanceGateNotifier(repository);

      await notifier.refresh();
      expect(notifier.status, MaintenanceGateStatus.disabled);

      final future = notifier.refresh(enterPending: false);
      expect(notifier.status, MaintenanceGateStatus.disabled);

      await future;
      expect(notifier.status, MaintenanceGateStatus.disabled);
    },
  );

  test('resume keep-last leaves disabled on network error', () async {
    final repository = _FakeAppConfigRepository(maintenanceMode: false);
    final notifier = MaintenanceGateNotifier(repository);

    await notifier.refresh();
    expect(notifier.status, MaintenanceGateStatus.disabled);

    repository.error = const SocketException('failed host lookup');
    await notifier.refresh(enterPending: false, keepLastOnFailure: true);

    expect(notifier.status, MaintenanceGateStatus.disabled);
  });

  test('resume keep-last leaves disabled on timeout', () async {
    final repository = _FakeAppConfigRepository(maintenanceMode: false);
    final notifier = MaintenanceGateNotifier(
      repository,
      fetchTimeout: const Duration(milliseconds: 1),
    );

    await notifier.refresh();
    expect(notifier.status, MaintenanceGateStatus.disabled);

    repository.responseDelay = const Duration(milliseconds: 20);
    await notifier.refresh(enterPending: false, keepLastOnFailure: true);

    expect(notifier.status, MaintenanceGateStatus.disabled);
  });

  test(
    'resume keep-last leaves disabled on non-network repository error',
    () async {
      final repository = _FakeAppConfigRepository(maintenanceMode: false);
      final notifier = MaintenanceGateNotifier(repository);

      await notifier.refresh();
      expect(notifier.status, MaintenanceGateStatus.disabled);

      repository.error = StateError('boom');
      await notifier.refresh(enterPending: false, keepLastOnFailure: true);

      expect(notifier.status, MaintenanceGateStatus.disabled);
    },
  );

  test('keep-last from pending still fail-closes on network error', () async {
    final notifier = MaintenanceGateNotifier(
      _FakeAppConfigRepository(
        error: const SocketException('failed host lookup'),
      ),
    );

    await notifier.refresh(keepLastOnFailure: true);

    expect(notifier.status, MaintenanceGateStatus.unreachable);
  });

  test(
    'resume keep-last still enables when the server reports maintenance',
    () async {
      final repository = _FakeAppConfigRepository(maintenanceMode: false);
      final notifier = MaintenanceGateNotifier(repository);

      await notifier.refresh();
      expect(notifier.status, MaintenanceGateStatus.disabled);

      repository.maintenanceMode = true;
      await notifier.refresh(enterPending: false, keepLastOnFailure: true);

      expect(notifier.status, MaintenanceGateStatus.enabled);
    },
  );

  test(
    'elapsed-window resume without keep-last fail-closes disabled to unreachable',
    () async {
      final repository = _FakeAppConfigRepository(maintenanceMode: false);
      final notifier = MaintenanceGateNotifier(repository);

      await notifier.refresh();
      expect(notifier.status, MaintenanceGateStatus.disabled);

      repository.error = const SocketException('failed host lookup');
      await notifier.refresh(enterPending: false);

      expect(notifier.status, MaintenanceGateStatus.unreachable);
    },
  );

  test(
    'keep-last does not freeze an enabled kill switch on network error',
    () async {
      final repository = _FakeAppConfigRepository(maintenanceMode: true);
      final notifier = MaintenanceGateNotifier(repository);

      await notifier.refresh();
      expect(notifier.status, MaintenanceGateStatus.enabled);

      repository.error = const SocketException('failed host lookup');
      await notifier.refresh(enterPending: false, keepLastOnFailure: true);

      expect(notifier.status, MaintenanceGateStatus.unreachable);
    },
  );
}

class _CompleterAppConfigRepository implements AppConfigRepository {
  _CompleterAppConfigRepository(this._completer);

  final Completer<bool> _completer;
  int calls = 0;

  @override
  Future<bool> fetchMaintenanceMode() {
    calls++;
    return _completer.future;
  }
}

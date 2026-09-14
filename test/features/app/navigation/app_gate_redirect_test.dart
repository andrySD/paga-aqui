import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/startup/maintenance_gate_notifier.dart';
import 'package:paga_aqui/features/connection_error/presentation/connection_error_page.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';

class _GateStatusNotifier extends ChangeNotifier {
  _GateStatusNotifier(this._status);

  LicenseGateStatus _status;

  LicenseGateStatus get status => _status;

  set status(LicenseGateStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }
}

class _MaintenanceStatusNotifier extends ChangeNotifier {
  _MaintenanceStatusNotifier(this._status);

  MaintenanceGateStatus _status;

  MaintenanceGateStatus get status => _status;

  set status(MaintenanceGateStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }
}

void main() {
  group('resolveAppGateRedirect', () {
    test('incomplete /map goes to onboarding', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: false,
          licenseGateStatus: LicenseGateStatus.pending,
          matchedLocation: MapRoute.path,
        ),
        OnboardingRoute.path,
      );
    });

    test('incomplete /license goes to onboarding', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: false,
          licenseGateStatus: LicenseGateStatus.locked,
          matchedLocation: LicenseRoute.path,
        ),
        OnboardingRoute.path,
      );
    });

    test('incomplete /onboarding stays', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: false,
          licenseGateStatus: LicenseGateStatus.pending,
          matchedLocation: OnboardingRoute.path,
        ),
        isNull,
      );
    });

    test('complete /onboarding goes to startup while gate is pending', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.pending,
          matchedLocation: OnboardingRoute.path,
        ),
        LicenseStartupRoute.path,
      );
    });

    test('complete pending /map goes to startup', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.pending,
          matchedLocation: MapRoute.path,
        ),
        LicenseStartupRoute.path,
      );
    });

    test('complete pending /startup stays', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.pending,
          matchedLocation: LicenseStartupRoute.path,
        ),
        isNull,
      );
    });

    test('complete locked /map goes to license', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.locked,
          matchedLocation: MapRoute.path,
        ),
        LicenseRoute.path,
      );
    });

    test('complete locked /auth goes to license', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.locked,
          matchedLocation: AuthRoute.path,
        ),
        LicenseRoute.path,
      );
    });

    test('complete locked /license stays', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.locked,
          matchedLocation: LicenseRoute.path,
        ),
        isNull,
      );
    });

    test('unlocked /license goes to map', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          matchedLocation: LicenseRoute.path,
        ),
        MapRoute.path,
      );
    });

    test('unlocked /map does not redirect', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          matchedLocation: MapRoute.path,
        ),
        isNull,
      );
    });

    test('trial available routes to intro and intro stays', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.trialAvailable,
          matchedLocation: MapRoute.path,
        ),
        TrialRoute.path,
      );
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.trialAvailable,
          matchedLocation: TrialRoute.path,
        ),
        isNull,
      );
    });

    test('manage license stays open for trial and unlocked access', () {
      for (final status in [
        LicenseGateStatus.trialAvailable,
        LicenseGateStatus.unlocked,
      ]) {
        expect(
          resolveAppGateRedirect(
            maintenanceGateStatus: MaintenanceGateStatus.disabled,
            isOnboardingCompleted: true,
            licenseGateStatus: status,
            matchedLocation: LicenseRoute.path,
            isManagingLicense: true,
          ),
          isNull,
        );
      }
    });

    test('license backend failure uses default connection route', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unreachable,
          matchedLocation: MapRoute.path,
        ),
        ConnectionErrorRoute.path,
      );
    });

    test('ID or consume failure requires access-verification variant', () {
      const expected = ConnectionErrorRoute(
        variant: ConnectionErrorRoute.accessVerificationValue,
      );
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.accessVerificationFailed,
          matchedLocation: MapRoute.path,
        ),
        expected.location,
      );
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.accessVerificationFailed,
          matchedLocation: ConnectionErrorRoute.path,
          connectionErrorVariant: ConnectionErrorRoute.accessVerificationValue,
        ),
        isNull,
      );
    });

    test('wrong or unknown error variant cannot override gate state', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.accessVerificationFailed,
          matchedLocation: ConnectionErrorRoute.path,
          connectionErrorVariant: 'made-up',
        ),
        const ConnectionErrorRoute(
          variant: ConnectionErrorRoute.accessVerificationValue,
        ).location,
      );
      expect(
        ConnectionErrorVariant.fromQuery('made-up'),
        ConnectionErrorVariant.connection,
      );
    });

    test('maintenance pending sends /map to startup', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.pending,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          matchedLocation: MapRoute.path,
        ),
        LicenseStartupRoute.path,
      );
    });

    test('maintenance enabled sends every route to maintenance', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.enabled,
          isOnboardingCompleted: false,
          licenseGateStatus: LicenseGateStatus.pending,
          matchedLocation: OnboardingRoute.path,
        ),
        MaintenanceRoute.path,
      );
    });

    test('maintenance route stays while maintenance is enabled', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.enabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          matchedLocation: MaintenanceRoute.path,
        ),
        isNull,
      );
    });

    test('unreachable sends every route to connection error', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.unreachable,
          isOnboardingCompleted: false,
          licenseGateStatus: LicenseGateStatus.pending,
          matchedLocation: OnboardingRoute.path,
        ),
        ConnectionErrorRoute.path,
      );
    });

    test(
      'unreachable maintenance yanks /map even when license is unlocked',
      () {
        expect(
          resolveAppGateRedirect(
            maintenanceGateStatus: MaintenanceGateStatus.unreachable,
            isOnboardingCompleted: true,
            licenseGateStatus: LicenseGateStatus.unlocked,
            matchedLocation: MapRoute.path,
          ),
          ConnectionErrorRoute.path,
        );
      },
    );

    test('pending license sends connection-error to startup', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.pending,
          matchedLocation: ConnectionErrorRoute.path,
        ),
        LicenseStartupRoute.path,
      );
    });

    test('connection error route stays while config is unreachable', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.unreachable,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          matchedLocation: ConnectionErrorRoute.path,
        ),
        isNull,
      );
    });

    test('unreachable lifts to map once config fetch succeeds', () {
      expect(
        resolveAppGateRedirect(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          matchedLocation: ConnectionErrorRoute.path,
        ),
        MapRoute.path,
      );
    });
  });

  group('GoRouter redirect wiring', () {
    Widget app({
      required MaintenanceGateStatus maintenanceGateStatus,
      required bool onboardingCompleted,
      required LicenseGateStatus licenseGateStatus,
      required String initialLocation,
    }) {
      final router = GoRouter(
        initialLocation: initialLocation,
        redirect: (context, state) => resolveAppGateRedirect(
          maintenanceGateStatus: maintenanceGateStatus,
          isOnboardingCompleted: onboardingCompleted,
          licenseGateStatus: licenseGateStatus,
          matchedLocation: state.matchedLocation,
        ),
        routes: [
          GoRoute(
            path: OnboardingRoute.path,
            builder: (_, _) => const Text('onboarding'),
          ),
          GoRoute(
            path: LicenseRoute.path,
            builder: (_, _) => const Text('license'),
          ),
          GoRoute(
            path: LicenseStartupRoute.path,
            builder: (_, _) => const Text('startup'),
          ),
          GoRoute(
            path: MaintenanceRoute.path,
            builder: (_, _) => const Text('maintenance'),
          ),
          GoRoute(
            path: ConnectionErrorRoute.path,
            builder: (_, _) => const Text('connection-error'),
          ),
          GoRoute(path: MapRoute.path, builder: (_, _) => const Text('map')),
          GoRoute(path: AuthRoute.path, builder: (_, _) => const Text('auth')),
        ],
      );
      return MaterialApp.router(routerConfig: router);
    }

    testWidgets('incomplete /map shows onboarding', (tester) async {
      await tester.pumpWidget(
        app(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          onboardingCompleted: false,
          licenseGateStatus: LicenseGateStatus.pending,
          initialLocation: MapRoute.path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('onboarding'), findsOneWidget);
      expect(find.text('map'), findsNothing);
    });

    testWidgets('complete pending /map shows startup gate', (tester) async {
      await tester.pumpWidget(
        app(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          onboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.pending,
          initialLocation: MapRoute.path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('startup'), findsOneWidget);
      expect(find.text('license'), findsNothing);
      expect(find.text('map'), findsNothing);
    });

    testWidgets('complete locked /map shows license', (tester) async {
      await tester.pumpWidget(
        app(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          onboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.locked,
          initialLocation: MapRoute.path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('license'), findsOneWidget);
      expect(find.text('map'), findsNothing);
    });

    testWidgets('unlocked /license shows map', (tester) async {
      await tester.pumpWidget(
        app(
          maintenanceGateStatus: MaintenanceGateStatus.disabled,
          onboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          initialLocation: LicenseRoute.path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('map'), findsOneWidget);
      expect(find.text('license'), findsNothing);
    });

    testWidgets('maintenance enabled /map shows maintenance', (tester) async {
      await tester.pumpWidget(
        app(
          maintenanceGateStatus: MaintenanceGateStatus.enabled,
          onboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          initialLocation: MapRoute.path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('maintenance'), findsOneWidget);
      expect(find.text('map'), findsNothing);
      expect(find.text('license'), findsNothing);
    });

    testWidgets('unreachable /map shows connection error', (tester) async {
      await tester.pumpWidget(
        app(
          maintenanceGateStatus: MaintenanceGateStatus.unreachable,
          onboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          initialLocation: MapRoute.path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('connection-error'), findsOneWidget);
      expect(find.text('maintenance'), findsNothing);
      expect(find.text('map'), findsNothing);
    });

    testWidgets('pending startup can resolve to map without painting license', (
      tester,
    ) async {
      final gate = _GateStatusNotifier(LicenseGateStatus.pending);
      final maintenance = _MaintenanceStatusNotifier(
        MaintenanceGateStatus.disabled,
      );
      final router = GoRouter(
        initialLocation: MapRoute.path,
        refreshListenable: Listenable.merge([gate, maintenance]),
        redirect: (context, state) => resolveAppGateRedirect(
          maintenanceGateStatus: maintenance.status,
          isOnboardingCompleted: true,
          licenseGateStatus: gate.status,
          matchedLocation: state.matchedLocation,
        ),
        routes: [
          GoRoute(
            path: OnboardingRoute.path,
            builder: (_, _) => const Text('onboarding'),
          ),
          GoRoute(
            path: LicenseRoute.path,
            builder: (_, _) => const Text('license'),
          ),
          GoRoute(
            path: LicenseStartupRoute.path,
            builder: (_, _) => const Text('startup'),
          ),
          GoRoute(
            path: MaintenanceRoute.path,
            builder: (_, _) => const Text('maintenance'),
          ),
          GoRoute(
            path: ConnectionErrorRoute.path,
            builder: (_, _) => const Text('connection-error'),
          ),
          GoRoute(path: MapRoute.path, builder: (_, _) => const Text('map')),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('startup'), findsOneWidget);
      expect(find.text('license'), findsNothing);

      gate.status = LicenseGateStatus.unlocked;
      await tester.pumpAndSettle();

      expect(find.text('map'), findsOneWidget);
      expect(find.text('license'), findsNothing);
    });

    testWidgets('maintenance can lift to map without painting license', (
      tester,
    ) async {
      final maintenance = _MaintenanceStatusNotifier(
        MaintenanceGateStatus.enabled,
      );
      final router = GoRouter(
        initialLocation: MapRoute.path,
        refreshListenable: maintenance,
        redirect: (context, state) => resolveAppGateRedirect(
          maintenanceGateStatus: maintenance.status,
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          matchedLocation: state.matchedLocation,
        ),
        routes: [
          GoRoute(
            path: LicenseStartupRoute.path,
            builder: (_, _) => const Text('startup'),
          ),
          GoRoute(
            path: MaintenanceRoute.path,
            builder: (_, _) => const Text('maintenance'),
          ),
          GoRoute(
            path: ConnectionErrorRoute.path,
            builder: (_, _) => const Text('connection-error'),
          ),
          GoRoute(path: MapRoute.path, builder: (_, _) => const Text('map')),
          GoRoute(
            path: LicenseRoute.path,
            builder: (_, _) => const Text('license'),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('maintenance'), findsOneWidget);
      expect(find.text('license'), findsNothing);

      maintenance.status = MaintenanceGateStatus.disabled;
      await tester.pumpAndSettle();

      expect(find.text('map'), findsOneWidget);
      expect(find.text('maintenance'), findsNothing);
      expect(find.text('license'), findsNothing);
    });
  });
}

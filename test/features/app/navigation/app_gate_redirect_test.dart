import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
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

void main() {
  group('resolveAppGateRedirect', () {
    test('incomplete /map goes to onboarding', () {
      expect(
        resolveAppGateRedirect(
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
          isOnboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          matchedLocation: MapRoute.path,
        ),
        isNull,
      );
    });
  });

  group('GoRouter redirect wiring', () {
    Widget app({
      required bool onboardingCompleted,
      required LicenseGateStatus licenseGateStatus,
      required String initialLocation,
    }) {
      final router = GoRouter(
        initialLocation: initialLocation,
        redirect: (context, state) => resolveAppGateRedirect(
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
          GoRoute(path: MapRoute.path, builder: (_, _) => const Text('map')),
          GoRoute(path: AuthRoute.path, builder: (_, _) => const Text('auth')),
        ],
      );
      return MaterialApp.router(routerConfig: router);
    }

    testWidgets('incomplete /map shows onboarding', (tester) async {
      await tester.pumpWidget(
        app(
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
          onboardingCompleted: true,
          licenseGateStatus: LicenseGateStatus.unlocked,
          initialLocation: LicenseRoute.path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('map'), findsOneWidget);
      expect(find.text('license'), findsNothing);
    });

    testWidgets('pending startup can resolve to map without painting license', (
      tester,
    ) async {
      final gate = _GateStatusNotifier(LicenseGateStatus.pending);
      final router = GoRouter(
        initialLocation: MapRoute.path,
        refreshListenable: gate,
        redirect: (context, state) => resolveAppGateRedirect(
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
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';

void main() {
  group('resolveAppGateRedirect', () {
    test('incomplete /map goes to onboarding', () {
      expect(
        resolveAppGateRedirect(
          isOnboardingCompleted: false,
          isLicenseUnlocked: false,
          matchedLocation: MapRoute.path,
        ),
        OnboardingRoute.path,
      );
    });

    test('incomplete /license goes to onboarding', () {
      expect(
        resolveAppGateRedirect(
          isOnboardingCompleted: false,
          isLicenseUnlocked: false,
          matchedLocation: LicenseRoute.path,
        ),
        OnboardingRoute.path,
      );
    });

    test('incomplete /onboarding stays', () {
      expect(
        resolveAppGateRedirect(
          isOnboardingCompleted: false,
          isLicenseUnlocked: false,
          matchedLocation: OnboardingRoute.path,
        ),
        isNull,
      );
    });

    test('complete /onboarding goes to license not map', () {
      expect(
        resolveAppGateRedirect(
          isOnboardingCompleted: true,
          isLicenseUnlocked: false,
          matchedLocation: OnboardingRoute.path,
        ),
        LicenseRoute.path,
      );
    });

    test('complete locked /map goes to license', () {
      expect(
        resolveAppGateRedirect(
          isOnboardingCompleted: true,
          isLicenseUnlocked: false,
          matchedLocation: MapRoute.path,
        ),
        LicenseRoute.path,
      );
    });

    test('complete locked /auth goes to license', () {
      expect(
        resolveAppGateRedirect(
          isOnboardingCompleted: true,
          isLicenseUnlocked: false,
          matchedLocation: AuthRoute.path,
        ),
        LicenseRoute.path,
      );
    });

    test('complete locked /license stays', () {
      expect(
        resolveAppGateRedirect(
          isOnboardingCompleted: true,
          isLicenseUnlocked: false,
          matchedLocation: LicenseRoute.path,
        ),
        isNull,
      );
    });

    test('unlocked /license goes to map', () {
      expect(
        resolveAppGateRedirect(
          isOnboardingCompleted: true,
          isLicenseUnlocked: true,
          matchedLocation: LicenseRoute.path,
        ),
        MapRoute.path,
      );
    });

    test('unlocked /map does not redirect', () {
      expect(
        resolveAppGateRedirect(
          isOnboardingCompleted: true,
          isLicenseUnlocked: true,
          matchedLocation: MapRoute.path,
        ),
        isNull,
      );
    });
  });

  group('GoRouter redirect wiring', () {
    Widget app({
      required bool onboardingCompleted,
      required bool licenseUnlocked,
      required String initialLocation,
    }) {
      final router = GoRouter(
        initialLocation: initialLocation,
        redirect: (context, state) => resolveAppGateRedirect(
          isOnboardingCompleted: onboardingCompleted,
          isLicenseUnlocked: licenseUnlocked,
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
          licenseUnlocked: false,
          initialLocation: MapRoute.path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('onboarding'), findsOneWidget);
      expect(find.text('map'), findsNothing);
    });

    testWidgets('complete locked /map shows license', (tester) async {
      await tester.pumpWidget(
        app(
          onboardingCompleted: true,
          licenseUnlocked: false,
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
          licenseUnlocked: true,
          initialLocation: LicenseRoute.path,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('map'), findsOneWidget);
      expect(find.text('license'), findsNothing);
    });
  });
}

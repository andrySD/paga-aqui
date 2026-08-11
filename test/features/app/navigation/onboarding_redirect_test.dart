import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';

void main() {
  group('resolveOnboardingRedirect', () {
    test('incomplete /map goes to onboarding', () {
      expect(
        resolveOnboardingRedirect(
          isCompleted: false,
          matchedLocation: MapRoute.path,
        ),
        OnboardingRoute.path,
      );
    });

    test('incomplete /auth goes to onboarding', () {
      expect(
        resolveOnboardingRedirect(
          isCompleted: false,
          matchedLocation: AuthRoute.path,
        ),
        OnboardingRoute.path,
      );
    });

    test('incomplete /favorites goes to onboarding', () {
      expect(
        resolveOnboardingRedirect(
          isCompleted: false,
          matchedLocation: FavoritesRoute.path,
        ),
        OnboardingRoute.path,
      );
    });

    test('incomplete /onboarding stays', () {
      expect(
        resolveOnboardingRedirect(
          isCompleted: false,
          matchedLocation: OnboardingRoute.path,
        ),
        isNull,
      );
    });

    test('complete /onboarding goes to map', () {
      expect(
        resolveOnboardingRedirect(
          isCompleted: true,
          matchedLocation: OnboardingRoute.path,
        ),
        MapRoute.path,
      );
    });

    test('complete /map does not redirect', () {
      expect(
        resolveOnboardingRedirect(
          isCompleted: true,
          matchedLocation: MapRoute.path,
        ),
        isNull,
      );
    });

    test('complete /auth does not redirect', () {
      expect(
        resolveOnboardingRedirect(
          isCompleted: true,
          matchedLocation: AuthRoute.path,
        ),
        isNull,
      );
    });
  });

  group('GoRouter redirect wiring', () {
    Widget app({required bool completed, required String initialLocation}) {
      final router = GoRouter(
        initialLocation: initialLocation,
        redirect: (context, state) => resolveOnboardingRedirect(
          isCompleted: completed,
          matchedLocation: state.matchedLocation,
        ),
        routes: [
          GoRoute(
            path: OnboardingRoute.path,
            builder: (_, __) => const Text('onboarding'),
          ),
          GoRoute(path: MapRoute.path, builder: (_, __) => const Text('map')),
          GoRoute(path: AuthRoute.path, builder: (_, __) => const Text('auth')),
        ],
      );
      return MaterialApp.router(routerConfig: router);
    }

    testWidgets('incomplete /map shows onboarding not map', (tester) async {
      await tester.pumpWidget(
        app(completed: false, initialLocation: MapRoute.path),
      );
      await tester.pumpAndSettle();
      expect(find.text('onboarding'), findsOneWidget);
      expect(find.text('map'), findsNothing);
    });

    testWidgets('incomplete /auth shows onboarding not auth', (tester) async {
      await tester.pumpWidget(
        app(completed: false, initialLocation: AuthRoute.path),
      );
      await tester.pumpAndSettle();
      expect(find.text('onboarding'), findsOneWidget);
      expect(find.text('auth'), findsNothing);
    });

    testWidgets('complete /onboarding shows map', (tester) async {
      await tester.pumpWidget(
        app(completed: true, initialLocation: OnboardingRoute.path),
      );
      await tester.pumpAndSettle();
      expect(find.text('map'), findsOneWidget);
      expect(find.text('onboarding'), findsNothing);
    });

    testWidgets('complete /map stays on map', (tester) async {
      await tester.pumpWidget(
        app(completed: true, initialLocation: MapRoute.path),
      );
      await tester.pumpAndSettle();
      expect(find.text('map'), findsOneWidget);
      expect(find.text('onboarding'), findsNothing);
    });
  });
}

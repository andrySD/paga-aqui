// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $onboardingRoute,
  $trialRoute,
  $licenseRoute,
  $licenseStartupRoute,
  $connectionErrorRoute,
  $maintenanceRoute,
  $authRoute,
  $appShellRouteData,
];

RouteBase get $onboardingRoute => GoRouteData.$route(
  path: '/onboarding',
  name: 'onboarding',
  hasOverriddenOnExit: false,
  factory: $OnboardingRoute._fromState,
);

mixin $OnboardingRoute on GoRouteData {
  static OnboardingRoute _fromState(GoRouterState state) =>
      const OnboardingRoute();

  @override
  String get location => GoRouteData.$location('/onboarding');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $trialRoute => GoRouteData.$route(
  path: '/trial',
  name: 'trial',
  hasOverriddenOnExit: false,
  factory: $TrialRoute._fromState,
);

mixin $TrialRoute on GoRouteData {
  static TrialRoute _fromState(GoRouterState state) => const TrialRoute();

  @override
  String get location => GoRouteData.$location('/trial');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $licenseRoute => GoRouteData.$route(
  path: '/license',
  name: 'license',
  hasOverriddenOnExit: false,
  factory: $LicenseRoute._fromState,
);

mixin $LicenseRoute on GoRouteData {
  static LicenseRoute _fromState(GoRouterState state) => LicenseRoute(
    manage:
        _$convertMapValue(
          'manage',
          state.uri.queryParameters,
          _$boolConverter,
        ) ??
        false,
  );

  LicenseRoute get _self => this as LicenseRoute;

  @override
  String get location => GoRouteData.$location(
    '/license',
    queryParams: {if (_self.manage != false) 'manage': _self.manage.toString()},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

T? _$convertMapValue<T>(
  String key,
  Map<String, String> map,
  T? Function(String) converter,
) {
  final value = map[key];
  return value == null ? null : converter(value);
}

bool _$boolConverter(String value) {
  switch (value) {
    case 'true':
      return true;
    case 'false':
      return false;
    default:
      throw UnsupportedError('Cannot convert "$value" into a bool.');
  }
}

RouteBase get $licenseStartupRoute => GoRouteData.$route(
  path: '/startup',
  name: 'startup',
  hasOverriddenOnExit: false,
  factory: $LicenseStartupRoute._fromState,
);

mixin $LicenseStartupRoute on GoRouteData {
  static LicenseStartupRoute _fromState(GoRouterState state) =>
      const LicenseStartupRoute();

  @override
  String get location => GoRouteData.$location('/startup');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $connectionErrorRoute => GoRouteData.$route(
  path: '/connection-error',
  name: 'connection-error',
  hasOverriddenOnExit: false,
  factory: $ConnectionErrorRoute._fromState,
);

mixin $ConnectionErrorRoute on GoRouteData {
  static ConnectionErrorRoute _fromState(GoRouterState state) =>
      ConnectionErrorRoute(variant: state.uri.queryParameters['variant']);

  ConnectionErrorRoute get _self => this as ConnectionErrorRoute;

  @override
  String get location => GoRouteData.$location(
    '/connection-error',
    queryParams: {if (_self.variant != null) 'variant': _self.variant},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $maintenanceRoute => GoRouteData.$route(
  path: '/maintenance',
  name: 'maintenance',
  hasOverriddenOnExit: false,
  factory: $MaintenanceRoute._fromState,
);

mixin $MaintenanceRoute on GoRouteData {
  static MaintenanceRoute _fromState(GoRouterState state) =>
      const MaintenanceRoute();

  @override
  String get location => GoRouteData.$location('/maintenance');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $authRoute => GoRouteData.$route(
  path: '/auth',
  name: 'auth',
  hasOverriddenOnExit: false,
  factory: $AuthRoute._fromState,
);

mixin $AuthRoute on GoRouteData {
  static AuthRoute _fromState(GoRouterState state) => const AuthRoute();

  @override
  String get location => GoRouteData.$location('/auth');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $appShellRouteData => StatefulShellRouteData.$route(
  factory: $AppShellRouteDataExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/map',
          name: 'map',
          hasOverriddenOnExit: false,
          factory: $MapRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/favorites',
          name: 'favorites',
          hasOverriddenOnExit: false,
          factory: $FavoritesRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/profile',
          name: 'profile',
          hasOverriddenOnExit: false,
          factory: $ProfileRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'my-places',
              name: 'my-places',
              hasOverriddenOnExit: false,
              parentNavigatorKey: MyPlacesRoute.$parentNavigatorKey,
              factory: $MyPlacesRoute._fromState,
            ),
          ],
        ),
      ],
    ),
  ],
);

extension $AppShellRouteDataExtension on AppShellRouteData {
  static AppShellRouteData _fromState(GoRouterState state) =>
      const AppShellRouteData();
}

mixin $MapRoute on GoRouteData {
  static MapRoute _fromState(GoRouterState state) =>
      MapRoute(placeId: state.uri.queryParameters['place-id']);

  MapRoute get _self => this as MapRoute;

  @override
  String get location => GoRouteData.$location(
    '/map',
    queryParams: {if (_self.placeId != null) 'place-id': _self.placeId},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $FavoritesRoute on GoRouteData {
  static FavoritesRoute _fromState(GoRouterState state) =>
      const FavoritesRoute();

  @override
  String get location => GoRouteData.$location('/favorites');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProfileRoute on GoRouteData {
  static ProfileRoute _fromState(GoRouterState state) => const ProfileRoute();

  @override
  String get location => GoRouteData.$location('/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $MyPlacesRoute on GoRouteData {
  static MyPlacesRoute _fromState(GoRouterState state) => const MyPlacesRoute();

  @override
  String get location => GoRouteData.$location('/profile/my-places');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

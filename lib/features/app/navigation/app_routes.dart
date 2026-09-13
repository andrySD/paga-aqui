import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/data/repositories/license/license_repository.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/navigation/app_page_transitions.dart';
import 'package:paga_aqui/features/app/shell/app_shell.dart';
import 'package:paga_aqui/features/app/startup/maintenance_gate_notifier.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/auth/presentation/auth_page.dart';
import 'package:paga_aqui/features/connection_error/presentation/connection_error_page.dart';
import 'package:paga_aqui/features/favorites/presentation/favorites_page.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/license_gate_notifier.dart';
import 'package:paga_aqui/features/license/presentation/license_page.dart';
import 'package:paga_aqui/features/license/presentation/license_startup_page.dart';
import 'package:paga_aqui/features/license/presentation/trial_intro_page.dart';
import 'package:paga_aqui/features/location/bloc/location_bloc.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/map_page.dart';
import 'package:paga_aqui/features/maintenance/presentation/maintenance_page.dart';
import 'package:paga_aqui/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:paga_aqui/features/onboarding/onboarding_animation_preloader.dart';
import 'package:paga_aqui/features/onboarding/presentation/onboarding_page.dart';
import 'package:paga_aqui/features/profile/my_places/bloc/my_places_bloc.dart';
import 'package:paga_aqui/features/profile/my_places/presentation/my_places_page.dart';
import 'package:paga_aqui/features/profile/presentation/profile_page.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

part 'app_routes.g.dart';

/// Root navigator — used by fullscreen routes outside the tab shell
/// (e.g. [MyPlacesRoute] via `$parentNavigatorKey`).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// App entry gate: onboarding first, then license, then the map shell.
String? resolveAppGateRedirect({
  required MaintenanceGateStatus maintenanceGateStatus,
  required bool isOnboardingCompleted,
  required LicenseGateStatus licenseGateStatus,
  required String matchedLocation,
  String? connectionErrorVariant,
  bool isManagingLicense = false,
}) {
  final onOnboarding = matchedLocation == OnboardingRoute.path;
  final onTrial = matchedLocation == TrialRoute.path;
  final onLicense = matchedLocation == LicenseRoute.path;
  final onStartup = matchedLocation == LicenseStartupRoute.path;
  final onMaintenance = matchedLocation == MaintenanceRoute.path;
  final onConnectionError = matchedLocation == ConnectionErrorRoute.path;

  if (maintenanceGateStatus == MaintenanceGateStatus.pending) {
    if (onStartup) return null;
    return LicenseStartupRoute.path;
  }

  if (maintenanceGateStatus == MaintenanceGateStatus.unreachable) {
    if (onConnectionError &&
        ConnectionErrorVariant.fromQuery(connectionErrorVariant) ==
            ConnectionErrorVariant.connection) {
      return null;
    }
    return ConnectionErrorRoute.path;
  }

  if (maintenanceGateStatus == MaintenanceGateStatus.enabled) {
    if (onMaintenance) return null;
    return MaintenanceRoute.path;
  }

  if (!isOnboardingCompleted) {
    if (onOnboarding) return null;
    return OnboardingRoute.path;
  }

  return switch (licenseGateStatus) {
    LicenseGateStatus.pending => onStartup ? null : LicenseStartupRoute.path,
    LicenseGateStatus.trialAvailable =>
      (onTrial || (onLicense && isManagingLicense)) ? null : TrialRoute.path,
    LicenseGateStatus.locked => onLicense ? null : LicenseRoute.path,
    LicenseGateStatus.unreachable =>
      (onConnectionError &&
              ConnectionErrorVariant.fromQuery(connectionErrorVariant) ==
                  ConnectionErrorVariant.connection)
          ? null
          : ConnectionErrorRoute.path,
    LicenseGateStatus.accessVerificationFailed =>
      (onConnectionError &&
              ConnectionErrorVariant.fromQuery(connectionErrorVariant) ==
                  ConnectionErrorVariant.accessVerification)
          ? null
          : const ConnectionErrorRoute(
              variant: ConnectionErrorRoute.accessVerificationValue,
            ).location,
    LicenseGateStatus.unlocked =>
      (onLicense && isManagingLicense)
          ? null
          : (onOnboarding ||
                onTrial ||
                onLicense ||
                onStartup ||
                onMaintenance ||
                onConnectionError)
          ? MapRoute.path
          : null,
  };
}

/// Builds the typed application router.
GoRouter buildAppRouter({
  String? initialLocation,
  bool debugLogDiagnostics = false,
  bool Function()? isOnboardingCompleted,
  MaintenanceGateStatus Function()? maintenanceGateStatus,
  LicenseGateStatus Function()? licenseGateStatus,
  Listenable? refreshListenable,
}) {
  bool onboardingDone() =>
      isOnboardingCompleted?.call() ?? di<OnboardingRepository>().isCompleted;

  MaintenanceGateStatus currentMaintenanceGateStatus() =>
      maintenanceGateStatus?.call() ?? di<MaintenanceGateNotifier>().status;

  LicenseGateStatus currentLicenseGateStatus() {
    if (licenseGateStatus != null) return licenseGateStatus();
    final gateNotifier = di<LicenseGateNotifier>();
    if (di<LicenseRepository>().isGateBypassed &&
        gateNotifier.status == LicenseGateStatus.pending) {
      return LicenseGateStatus.unlocked;
    }
    return gateNotifier.status;
  }

  String defaultInitialLocation() {
    final maintenance = currentMaintenanceGateStatus();
    if (maintenance == MaintenanceGateStatus.pending) {
      return LicenseStartupRoute.path;
    }
    if (maintenance == MaintenanceGateStatus.unreachable) {
      return ConnectionErrorRoute.path;
    }
    if (maintenance == MaintenanceGateStatus.enabled) {
      return MaintenanceRoute.path;
    }
    if (!onboardingDone()) return OnboardingRoute.path;
    return switch (currentLicenseGateStatus()) {
      LicenseGateStatus.pending => LicenseStartupRoute.path,
      LicenseGateStatus.trialAvailable => TrialRoute.path,
      LicenseGateStatus.locked => LicenseRoute.path,
      LicenseGateStatus.unlocked => MapRoute.path,
      LicenseGateStatus.unreachable => ConnectionErrorRoute.path,
      LicenseGateStatus.accessVerificationFailed => const ConnectionErrorRoute(
        variant: ConnectionErrorRoute.accessVerificationValue,
      ).location,
    };
  }

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    routes: $appRoutes,
    initialLocation: initialLocation ?? defaultInitialLocation(),
    debugLogDiagnostics: debugLogDiagnostics,
    refreshListenable: refreshListenable,
    redirect: (context, state) => resolveAppGateRedirect(
      maintenanceGateStatus: currentMaintenanceGateStatus(),
      isOnboardingCompleted: onboardingDone(),
      licenseGateStatus: currentLicenseGateStatus(),
      matchedLocation: state.matchedLocation,
      connectionErrorVariant: state.uri.queryParameters['variant'],
      isManagingLicense: state.uri.queryParameters['manage'] == 'true',
    ),
  );
}

@TypedGoRoute<OnboardingRoute>(
  path: OnboardingRoute.path,
  name: OnboardingRoute.name,
)
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  const OnboardingRoute();

  static const String path = '/onboarding';
  static const String name = 'onboarding';

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return AppFadeScalePage<void>(
      key: state.pageKey,
      child: BlocProvider(
        create: (_) => OnboardingBloc(
          di<OnboardingRepository>(),
          animationPreloader: di<OnboardingAnimationPreloader>(),
        )..add(const OnboardingEvent.started()),
        child: const OnboardingPage(),
      ),
    );
  }
}

@TypedGoRoute<TrialRoute>(path: TrialRoute.path, name: TrialRoute.name)
class TrialRoute extends GoRouteData with $TrialRoute {
  const TrialRoute();

  static const String path = '/trial';
  static const String name = 'trial';

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return AppFadeScalePage<void>(
      key: state.pageKey,
      child: const TrialIntroPage(),
    );
  }
}

@TypedGoRoute<LicenseRoute>(path: LicenseRoute.path, name: LicenseRoute.name)
class LicenseRoute extends GoRouteData with $LicenseRoute {
  const LicenseRoute({this.manage = false});

  static const String path = '/license';
  static const String name = 'license';

  final bool manage;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return AppFadeScalePage<void>(
      key: state.pageKey,
      child: LicenseGatePage(manageMode: manage),
    );
  }
}

@TypedGoRoute<LicenseStartupRoute>(
  path: LicenseStartupRoute.path,
  name: LicenseStartupRoute.name,
)
class LicenseStartupRoute extends GoRouteData with $LicenseStartupRoute {
  const LicenseStartupRoute();

  static const String path = '/startup';
  static const String name = 'startup';

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return AppFadeScalePage<void>(
      key: state.pageKey,
      child: const LicenseStartupPage(),
    );
  }
}

@TypedGoRoute<ConnectionErrorRoute>(
  path: ConnectionErrorRoute.path,
  name: ConnectionErrorRoute.name,
)
class ConnectionErrorRoute extends GoRouteData with $ConnectionErrorRoute {
  const ConnectionErrorRoute({this.variant});

  static const String path = '/connection-error';
  static const String name = 'connection-error';
  static const String accessVerificationValue = 'accessVerification';

  final String? variant;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final resolvedVariant = ConnectionErrorVariant.fromQuery(variant);
    final l10n = context.l10n;
    final config = switch (resolvedVariant) {
      ConnectionErrorVariant.connection => RetryErrorPageConfig(
        animation: Assets.noInternet,
        animationKey: const Key('connection-error-animation'),
        animationSemantics: l10n.connectionErrorAnimationSemantics,
        title: l10n.connectionErrorTitle,
        onRetry: () => _retry(context, accessOnly: false),
      ),
      ConnectionErrorVariant.accessVerification => RetryErrorPageConfig(
        animation: Assets.noAccess,
        animationKey: const Key('access-verification-error-animation'),
        animationSemantics: l10n.accessVerificationErrorAnimationSemantics,
        title: l10n.accessVerificationErrorTitle,
        subtitle: l10n.accessVerificationErrorSubtitle,
        repeat: false,
        onRetry: () => _retry(context, accessOnly: true),
      ),
    };
    return AppFadeScalePage<void>(
      key: state.pageKey,
      child: ConnectionErrorPage(config: config),
    );
  }

  Future<void> _retry(BuildContext context, {required bool accessOnly}) async {
    final licenseBloc = context.read<LicenseBloc>();
    final licenseGate = di<LicenseGateNotifier>();
    final statusBefore = licenseGate.status;
    final maintenanceGate = di<MaintenanceGateNotifier>();

    await maintenanceGate.refresh(enterPending: false);
    if (!maintenanceGate.isDisabled) return;

    if (accessOnly) {
      if (statusBefore == LicenseGateStatus.accessVerificationFailed &&
          licenseGate.status == LicenseGateStatus.accessVerificationFailed) {
        await licenseBloc.retry(enterGatePending: false);
      }
      return;
    }

    if ((statusBefore == LicenseGateStatus.unreachable ||
            statusBefore == LicenseGateStatus.accessVerificationFailed) &&
        licenseGate.status == statusBefore) {
      await licenseBloc.retry(enterGatePending: false);
    } else if (statusBefore == LicenseGateStatus.unlocked &&
        licenseGate.status == LicenseGateStatus.unlocked) {
      licenseBloc.add(const LicenseEvent.appResumed());
    }
  }
}

@TypedGoRoute<MaintenanceRoute>(
  path: MaintenanceRoute.path,
  name: MaintenanceRoute.name,
)
class MaintenanceRoute extends GoRouteData with $MaintenanceRoute {
  const MaintenanceRoute();

  static const String path = '/maintenance';
  static const String name = 'maintenance';

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return AppFadeScalePage<void>(
      key: state.pageKey,
      child: const MaintenancePage(),
    );
  }
}

@TypedGoRoute<AuthRoute>(path: AuthRoute.path, name: AuthRoute.name)
class AuthRoute extends GoRouteData with $AuthRoute {
  const AuthRoute();

  static const String path = '/auth';
  static const String name = 'auth';

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return AppFadeScalePage<void>(key: state.pageKey, child: const AuthPage());
  }
}

@TypedStatefulShellRoute<AppShellRouteData>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<MapBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<MapRoute>(path: MapRoute.path, name: MapRoute.name),
      ],
    ),
    TypedStatefulShellBranch<FavoritesBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<FavoritesRoute>(
          path: FavoritesRoute.path,
          name: FavoritesRoute.name,
        ),
      ],
    ),
    TypedStatefulShellBranch<ProfileBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ProfileRoute>(
          path: ProfileRoute.path,
          name: ProfileRoute.name,
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<MyPlacesRoute>(
              path: MyPlacesRoute.path,
              name: MyPlacesRoute.name,
            ),
          ],
        ),
      ],
    ),
  ],
)
class AppShellRouteData extends StatefulShellRouteData {
  const AppShellRouteData();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return AppShell(navigationShell: navigationShell);
  }
}

class MapBranchData extends StatefulShellBranchData {
  const MapBranchData();
}

class FavoritesBranchData extends StatefulShellBranchData {
  const FavoritesBranchData();
}

class ProfileBranchData extends StatefulShellBranchData {
  const ProfileBranchData();
}

/// Keeps [MapBloc] alive across `/map?placeId=` query updates.
final GlobalKey<_MapTabState> _mapTabKey = GlobalKey<_MapTabState>();

class MapRoute extends GoRouteData with $MapRoute {
  const MapRoute({this.placeId});

  /// Optional place to center and open when opening the map tab.
  final String? placeId;

  static const String path = '/map';
  static const String name = 'map';

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return MapTab(key: _mapTabKey, focusPlaceId: placeId);
  }
}

class MapTab extends StatefulWidget {
  const MapTab({super.key, this.focusPlaceId});

  final String? focusPlaceId;

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  late final MapBloc _bloc = MapBloc(di<PlacesRepository>())
    ..add(const MapEvent.started());

  @override
  void initState() {
    super.initState();
    _requestFocusIfNeeded(widget.focusPlaceId);
  }

  @override
  void didUpdateWidget(covariant MapTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusPlaceId != null &&
        widget.focusPlaceId != oldWidget.focusPlaceId) {
      _requestFocusIfNeeded(widget.focusPlaceId);
    }
  }

  void _requestFocusIfNeeded(String? placeId) {
    if (placeId == null || placeId.isEmpty) return;
    _bloc.add(MapEvent.focusPlaceRequested(placeId: placeId));
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _bloc),
        BlocProvider(create: (_) => LocationBloc(di<LocationRepository>())),
      ],
      child: const MapPage(),
    );
  }
}

class FavoritesRoute extends GoRouteData with $FavoritesRoute {
  const FavoritesRoute();

  static const String path = '/favorites';
  static const String name = 'favorites';

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const FavoritesPage();
  }
}

class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  static const String path = '/profile';
  static const String name = 'profile';

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ProfilePage();
  }
}

/// Fullscreen over the tab shell (root navigator) so Profile branch state stays
/// at `/profile` when switching tabs — avoids Mis lugares flash on return.
///
/// TODO: Later put Mis lugares back inside the shell (drop `$parentNavigatorKey`)
/// without reintroducing the IndexedStack restore flash.
class MyPlacesRoute extends GoRouteData with $MyPlacesRoute {
  const MyPlacesRoute();

  static const String path = 'my-places';
  static const String name = 'my-places';

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final userId = context.read<AuthBloc>().state.user?.id;
    final Widget child;
    if (userId == null || userId.isEmpty) {
      child = const ProfilePage();
    } else {
      child = BlocProvider(
        create: (_) =>
            MyPlacesBloc(repository: di<PlacesRepository>(), userId: userId)
              ..add(const MyPlacesEvent.started()),
        child: const MyPlacesPage(),
      );
    }
    return AppFadeScalePage<void>(key: state.pageKey, child: child);
  }
}

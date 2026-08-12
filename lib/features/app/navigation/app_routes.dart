import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:paga_aqui/data/repositories/location/location_repository.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/navigation/app_page_transitions.dart';
import 'package:paga_aqui/features/app/shell/app_shell.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/auth/presentation/auth_page.dart';
import 'package:paga_aqui/features/favorites/presentation/favorites_page.dart';
import 'package:paga_aqui/features/location/bloc/location_bloc.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/map_page.dart';
import 'package:paga_aqui/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:paga_aqui/features/onboarding/onboarding_animation_preloader.dart';
import 'package:paga_aqui/features/onboarding/presentation/onboarding_page.dart';
import 'package:paga_aqui/features/profile/my_places/bloc/my_places_bloc.dart';
import 'package:paga_aqui/features/profile/my_places/presentation/my_places_page.dart';
import 'package:paga_aqui/features/profile/presentation/profile_page.dart';
import 'package:paga_aqui/features/routing/presentation/directions_page.dart';

part 'app_routes.g.dart';

/// Root navigator — used by fullscreen routes outside the tab shell
/// (e.g. [MyPlacesRoute] via `$parentNavigatorKey`).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// First-run gate: incomplete users stay on `/onboarding`; completed users
/// cannot return there.
String? resolveOnboardingRedirect({
  required bool isCompleted,
  required String matchedLocation,
}) {
  final onOnboarding = matchedLocation == OnboardingRoute.path;
  if (!isCompleted && !onOnboarding) return OnboardingRoute.path;
  if (isCompleted && onOnboarding) return MapRoute.path;
  return null;
}

/// Builds the typed application router.
GoRouter buildAppRouter({
  String? initialLocation,
  bool debugLogDiagnostics = false,
  bool Function()? isOnboardingCompleted,
}) {
  bool completed() =>
      isOnboardingCompleted?.call() ?? di<OnboardingRepository>().isCompleted;

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    routes: $appRoutes,
    initialLocation:
        initialLocation ?? (completed() ? MapRoute.path : OnboardingRoute.path),
    debugLogDiagnostics: debugLogDiagnostics,
    redirect: (context, state) => resolveOnboardingRedirect(
      isCompleted: completed(),
      matchedLocation: state.matchedLocation,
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

@TypedGoRoute<DirectionsRoute>(
  path: DirectionsRoute.path,
  name: DirectionsRoute.name,
)
class DirectionsRoute extends GoRouteData with $DirectionsRoute {
  const DirectionsRoute({
    required this.placeId,
    required this.placeTitle,
    required this.destinationLat,
    required this.destinationLng,
  });

  final String placeId;
  final String placeTitle;
  final double destinationLat;
  final double destinationLng;

  static const String path = '/directions';
  static const String name = 'directions';
  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return AppFadeScalePage<void>(
      key: state.pageKey,
      child: DirectionsPage(
        placeTitle: placeTitle,
        destination: LatLng(destinationLat, destinationLng),
      ),
    );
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

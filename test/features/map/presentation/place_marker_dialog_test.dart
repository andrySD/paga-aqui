import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';
import 'package:paga_aqui/features/map/bloc/place_report_cubit.dart';
import 'package:paga_aqui/features/map/presentation/place_details_dialog.dart';
import 'package:paga_aqui/features/map/presentation/place_marker.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

Place _samplePlace({
  String title = 'Cafe La Habana',
  String description = 'Accepts transfers until 8pm',
  String? createdBy,
  int reportCount = 0,
}) {
  return Place(
    id: 'p1',
    title: title,
    description: description,
    lat: 23.1,
    lng: -82.4,
    createdAt: DateTime.utc(2026, 1, 1),
    createdBy: createdBy,
    reportCount: reportCount,
  );
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.user});

  final supabase.User? user;

  @override
  supabase.Session? get currentSession => null;

  @override
  supabase.User? get currentUser => user;

  @override
  Stream<supabase.AuthState> get onAuthStateChange => const Stream.empty();

  @override
  Future<UnionState<supabase.User>> signInWithGoogle() async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<bool>> signOut() async => const UnionState.data(true);
}

class _FakeFavoritesRepository implements FavoritesRepository {
  @override
  List<String> loadCachedIds(String userId) => const [];

  @override
  Future<List<Place>> loadCachedPlaces(String userId) async => const [];

  @override
  Future<UnionState<List<String>>> syncFromRemote(String userId) async =>
      const UnionState.empty();

  @override
  Future<UnionState<List<String>>> add(String userId, String placeId) async =>
      UnionState.data([placeId]);

  @override
  Future<UnionState<List<String>>> remove(
    String userId,
    String placeId,
  ) async => const UnionState.empty();
}

class _FakePlacesRepository implements PlacesRepository {
  final _changes = StreamController<PlacesChange>.broadcast();
  int reportCalls = 0;
  UnionState<Place>? reportResult;

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => const [];

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> fetchAll() async => const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async => const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async => const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> report(String placeId) async {
    reportCalls++;
    return reportResult ??
        UnionState.data(_samplePlace().copyWith(reportCount: 1));
  }

  void dispose() => _changes.close();
}

Widget _wrap(
  Widget child, {
  PlacesRepository? placesRepo,
  AuthRepository? authRepo,
}) {
  final places = placesRepo ?? _FakePlacesRepository();
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            AuthBloc(authRepo ?? _FakeAuthRepository())
              ..add(const AuthEvent.started()),
      ),
      BlocProvider(
        create: (_) => FavoritesBloc(
          repository: _FakeFavoritesRepository(),
          placesRepository: places,
        ),
      ),
      BlocProvider(create: (_) => PlaceReportCubit(places)),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColorScheme.light.markerColor,
        ),
        extensions: const [AppColorScheme.light],
      ),
      home: Scaffold(body: child),
    ),
  );
}

Widget _wrapWithRouter({
  required GoRouter router,
  required PlacesRepository placesRepo,
}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            AuthBloc(_FakeAuthRepository())..add(const AuthEvent.started()),
      ),
      BlocProvider(
        create: (_) => FavoritesBloc(
          repository: _FakeFavoritesRepository(),
          placesRepository: placesRepo,
        ),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColorScheme.light.markerColor,
        ),
        extensions: const [AppColorScheme.light],
      ),
    ),
  );
}

supabase.User _user(String id) => supabase.User(
  id: id,
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: DateTime.utc(2026, 1, 1).toIso8601String(),
);

void main() {
  group('PlaceMarker', () {
    testWidgets('shows place title label', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlaceMarker(
            place: _samplePlace(),
            markerColor: AppColorScheme.light.markerColor,
          ),
        ),
      );

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.byIcon(Icons.location_on), findsOneWidget);
    });

    testWidgets('tap opens place details dialog via show with repository', (
      tester,
    ) async {
      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return PlaceMarker(
                place: _samplePlace(),
                markerColor: AppColorScheme.light.markerColor,
              );
            },
          ),
          placesRepo: placesRepo,
        ),
      );

      // PlaceMarker calls show() without repository (uses di). Open explicitly.
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => PlaceDetailsDialog.show(
                  context,
                  place: _samplePlace(),
                  repository: placesRepo,
                ),
                child: const Text('open'),
              );
            },
          ),
          placesRepo: placesRepo,
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailsDialog), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    });
  });

  group('PlaceDetailsDialog', () {
    testWidgets('get directions closes dialog and opens the route page', (
      tester,
    ) async {
      final placesRepo = _FakePlacesRepository();
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () => PlaceDetailsDialog.show(
                  context,
                  place: _samplePlace(),
                  repository: placesRepo,
                ),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(
            path: '/directions',
            builder: (context, state) =>
                const Scaffold(body: Text('directions destination')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _wrapWithRouter(router: router, placesRepo: placesRepo),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Get directions'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailsDialog), findsNothing);
      expect(find.text('directions destination'), findsOneWidget);
    });

    testWidgets('shows title description report and closes', (tester) async {
      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsDialog(place: _samplePlace()),
          placesRepo: placesRepo,
        ),
      );

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailsDialog), findsNothing);
    });

    testWidgets('omits empty description', (tester) async {
      await tester.pumpWidget(
        _wrap(PlaceDetailsDialog(place: _samplePlace(description: '   '))),
      );

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.text('   '), findsNothing);
    });

    testWidgets('signed-out report shows message and does not call repo', (
      tester,
    ) async {
      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsDialog(place: _samplePlace()),
          placesRepo: placesRepo,
        ),
      );

      await tester.tap(find.byIcon(Icons.flag_outlined));
      await tester.pump();

      expect(find.text('Sign in to report a place.'), findsOneWidget);
      expect(placesRepo.reportCalls, 0);
    });

    testWidgets('successful report shows snackbar and closes', (tester) async {
      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => PlaceDetailsDialog.show(
                  context,
                  place: _samplePlace(createdBy: 'owner-1'),
                  repository: placesRepo,
                ),
                child: const Text('open'),
              );
            },
          ),
          placesRepo: placesRepo,
          authRepo: _FakeAuthRepository(user: _user('reporter-1')),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.flag_outlined));
      await tester.pumpAndSettle();

      // Confirmation is required before the report is sent.
      expect(placesRepo.reportCalls, 0);
      expect(find.text('Report this place?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Report'));
      await tester.pumpAndSettle();

      expect(placesRepo.reportCalls, 1);
      expect(find.text('Thanks. We received your report.'), findsOneWidget);
      expect(find.byType(PlaceDetailsDialog), findsNothing);
    });

    testWidgets('report confirmation cancel does not call repo', (
      tester,
    ) async {
      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => PlaceDetailsDialog.show(
                  context,
                  place: _samplePlace(createdBy: 'owner-1'),
                  repository: placesRepo,
                ),
                child: const Text('open'),
              );
            },
          ),
          placesRepo: placesRepo,
          authRepo: _FakeAuthRepository(user: _user('reporter-1')),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.flag_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Report this place?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(placesRepo.reportCalls, 0);
      // Confirmation dismissed but the details dialog stays open.
      expect(find.text('Report this place?'), findsNothing);
      expect(find.byType(PlaceDetailsDialog), findsOneWidget);
    });

    testWidgets('duplicate report shows already-reported snackbar', (
      tester,
    ) async {
      final placesRepo = _FakePlacesRepository()
        ..reportResult = const UnionState.error(
          code: 'already_reported',
          message: 'dup',
        );

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => PlaceDetailsDialog.show(
                  context,
                  place: _samplePlace(createdBy: 'owner-1'),
                  repository: placesRepo,
                ),
                child: const Text('open'),
              );
            },
          ),
          placesRepo: placesRepo,
          authRepo: _FakeAuthRepository(user: _user('reporter-1')),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.flag_outlined));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Report'));
      await tester.pumpAndSettle();

      expect(find.text('You already reported this place.'), findsOneWidget);
    });

    testWidgets('hides report action for own place', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsDialog(place: _samplePlace(createdBy: 'owner-1')),
          authRepo: _FakeAuthRepository(user: _user('owner-1')),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.flag_outlined), findsNothing);
    });

    testWidgets('shows description label above description', (tester) async {
      await tester.pumpWidget(_wrap(PlaceDetailsDialog(place: _samplePlace())));
      await tester.pump();

      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);
    });

    testWidgets('hides description label when description empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(PlaceDetailsDialog(place: _samplePlace(description: '   '))),
      );
      await tester.pump();

      expect(find.text('Description'), findsNothing);
    });

    testWidgets('shows report-status indicator and info dialog when reported', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(PlaceDetailsDialog(place: _samplePlace(reportCount: 11))),
      );
      await tester.pump();

      expect(
        find.text('This place has reports from other users.'),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Several users reported problems'),
        findsOneWidget,
      );
    });

    testWidgets('omits report-status indicator below threshold', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(PlaceDetailsDialog(place: _samplePlace(reportCount: 10))),
      );
      await tester.pump();

      expect(
        find.text('This place has reports from other users.'),
        findsNothing,
      );
      expect(find.byIcon(Icons.info_outline), findsNothing);
    });

    testWidgets('keeps symmetric side margins on narrow screens', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_wrap(PlaceDetailsDialog(place: _samplePlace())));
      await tester.pump();

      // The card is wrapped in a symmetric horizontal inset so it never
      // touches the screen edges on narrow devices.
      final cardWidth = tester
          .getSize(
            find
                .descendant(
                  of: find.byType(PlaceDetailsDialog),
                  matching: find.byType(ConstrainedBox),
                )
                .first,
          )
          .width;
      // 320 screen minus 24px margin per side leaves at most 272px.
      expect(cardWidth, lessThanOrEqualTo(320 - 48 + 0.5));
    });
  });
}

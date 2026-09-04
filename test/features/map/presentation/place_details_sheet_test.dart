import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/share/app_share.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';
import 'package:paga_aqui/features/map/bloc/place_report_cubit.dart';
import 'package:paga_aqui/features/map/bloc/place_share_cubit.dart';
import 'package:paga_aqui/features/map/presentation/place_details_sheet.dart';
import 'package:paga_aqui/features/map/presentation/place_marker.dart';
import 'package:paga_aqui/features/map/presentation/place_type_chip.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

Place _samplePlace({
  String title = 'Cafe La Habana',
  String description = 'Accepts transfers until 8pm',
  String? createdBy,
  int reportCount = 0,
  List<PlaceType> types = const [],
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
    types: types,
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

  @override
  Future<UnionState<bool>> deleteAccount({required bool hidePlaces}) async =>
      const UnionState.error(code: 'unused', message: '');
}

class _FakeFavoritesRepository implements FavoritesRepository {
  _FakeFavoritesRepository({this.cachedIds = const []});

  final List<String> cachedIds;

  @override
  List<String> loadCachedIds(String userId) => cachedIds;

  @override
  Future<List<Place>> loadCachedPlaces(String userId) async => const [];

  @override
  Future<UnionState<List<String>>> syncFromRemote(String userId) async =>
      cachedIds.isEmpty ? const UnionState.empty() : UnionState.data(cachedIds);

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
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) async =>
      const UnionState.empty();

  @override
  Future<UnionState<List<Place>>> fetchAll() async => const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async => const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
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

  @override
  Future<void> hideOwnedInCache(String userId) async {}

  void dispose() => _changes.close();
}

class _FakeAppShare implements AppShare {
  AppShareResult result = AppShareResult.dismissed;
  Completer<AppShareResult>? pending;
  final messages = <String>[];

  @override
  Future<AppShareResult> shareText(String text) {
    messages.add(text);
    return pending?.future ?? Future.value(result);
  }
}

Widget _wrap(
  Widget child, {
  PlacesRepository? placesRepo,
  AuthRepository? authRepo,
  AppShare? appShare,
  String? favoritesUserId,
  List<String> favoriteIds = const [],
}) {
  final places = placesRepo ?? _FakePlacesRepository();
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => AuthBloc(
          authRepo ?? _FakeAuthRepository(),
          placesRepository: places,
        )..add(const AuthEvent.started()),
      ),
      BlocProvider(
        create: (_) {
          final bloc = FavoritesBloc(
            repository: _FakeFavoritesRepository(cachedIds: favoriteIds),
            placesRepository: places,
          );
          if (favoritesUserId != null) {
            bloc.add(FavoritesEvent.authChanged(userId: favoritesUserId));
          }
          return bloc;
        },
      ),
      BlocProvider(create: (_) => PlaceReportCubit(places)),
      BlocProvider(create: (_) => PlaceShareCubit(appShare ?? _FakeAppShare())),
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

Finder findAppSvg(SvgGenImage asset) {
  return find.byWidgetPredicate(
    (widget) => widget is AppSvgIcon && widget.asset.path == asset.path,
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
      expect(findAppSvg(Assets.icons.locationPin), findsOneWidget);
      expect(find.byIcon(Icons.location_on), findsNothing);
    });

    testWidgets('tap opens place details sheet via show with repository', (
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
                onPressed: () => PlaceDetailsSheet.show(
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

      expect(find.byType(PlaceDetailsSheet), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(findAppSvg(Assets.icons.navFavorite), findsOneWidget);
      expect(findAppSvg(Assets.icons.flag), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsNothing);
      expect(find.byIcon(Icons.flag_outlined), findsNothing);
    });
  });

  group('PlaceDetailsSheet', () {
    testWidgets('shows title description report and closes', (tester) async {
      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(PlaceDetailsSheet(place: _samplePlace()), placesRepo: placesRepo),
      );

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);
      expect(findAppSvg(Assets.icons.flag), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailsSheet), findsNothing);
    });

    testWidgets('omits empty description', (tester) async {
      await tester.pumpWidget(
        _wrap(PlaceDetailsSheet(place: _samplePlace(description: '   '))),
      );

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.text('   '), findsNothing);
    });

    testWidgets('signed-out report shows message and does not call repo', (
      tester,
    ) async {
      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(PlaceDetailsSheet(place: _samplePlace()), placesRepo: placesRepo),
      );

      await tester.tap(findAppSvg(Assets.icons.flag));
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
                onPressed: () => PlaceDetailsSheet.show(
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

      await tester.tap(findAppSvg(Assets.icons.flag));
      await tester.pumpAndSettle();

      // Confirmation is required before the report is sent.
      expect(placesRepo.reportCalls, 0);
      expect(find.text('Report this place?'), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(PlaceDetailsSheet), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Report this place?')).textAlign,
        TextAlign.center,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Report'));
      await tester.pumpAndSettle();

      expect(placesRepo.reportCalls, 1);
      expect(find.text('Thanks. We received your report.'), findsOneWidget);
      expect(find.byType(PlaceDetailsSheet), findsNothing);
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
                onPressed: () => PlaceDetailsSheet.show(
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

      await tester.tap(findAppSvg(Assets.icons.flag));
      await tester.pumpAndSettle();

      expect(find.text('Report this place?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(placesRepo.reportCalls, 0);
      // Confirmation dismissed but the details sheet stays open.
      expect(find.text('Report this place?'), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(PlaceDetailsSheet), findsOneWidget);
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
                onPressed: () => PlaceDetailsSheet.show(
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

      await tester.tap(findAppSvg(Assets.icons.flag));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Report'));
      await tester.pumpAndSettle();

      expect(find.text('You already reported this place.'), findsOneWidget);
    });

    testWidgets('already-favorited place shows filled heart svg not Material', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsSheet(place: _samplePlace()),
          authRepo: _FakeAuthRepository(user: _user('reporter-1')),
          favoritesUserId: 'reporter-1',
          favoriteIds: const ['p1'],
        ),
      );
      await tester.pumpAndSettle();

      expect(findAppSvg(Assets.icons.navFavoriteFilled), findsOneWidget);
      expect(findAppSvg(Assets.icons.navFavorite), findsNothing);
      expect(find.byIcon(Icons.favorite), findsNothing);
      expect(find.byIcon(Icons.favorite_border), findsNothing);
    });

    testWidgets('hides report action for own place', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsSheet(place: _samplePlace(createdBy: 'owner-1')),
          authRepo: _FakeAuthRepository(user: _user('owner-1')),
        ),
      );
      await tester.pump();

      expect(findAppSvg(Assets.icons.flag), findsNothing);
      expect(findAppSvg(Assets.icons.share), findsOneWidget);
      expect(find.byIcon(Icons.flag_outlined), findsNothing);
    });

    testWidgets('shows share action while signed out', (tester) async {
      await tester.pumpWidget(_wrap(PlaceDetailsSheet(place: _samplePlace())));

      expect(findAppSvg(Assets.icons.share), findsOneWidget);
      expect(find.byTooltip('Share this place'), findsOneWidget);
    });

    testWidgets('share sends localized place payload without authentication', (
      tester,
    ) async {
      final appShare = _FakeAppShare();
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsSheet(place: _samplePlace(types: const [PlaceType.cafe])),
          appShare: appShare,
        ),
      );

      await tester.tap(findAppSvg(Assets.icons.share));
      await tester.pump();

      expect(appShare.messages, hasLength(1));
      expect(appShare.messages.single, contains('Cafe La Habana\nCafé'));
      expect(appShare.messages.single, contains('23.1%2C-82.4'));
      expect(
        appShare.messages.single,
        endsWith('Shared from the Paga Aquí app'),
      );
    });

    testWidgets('dismissed share stays silent and keeps details open', (
      tester,
    ) async {
      final appShare = _FakeAppShare();
      await tester.pumpWidget(
        _wrap(PlaceDetailsSheet(place: _samplePlace()), appShare: appShare),
      );

      await tester.tap(findAppSvg(Assets.icons.share));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(PlaceDetailsSheet), findsOneWidget);
    });

    testWidgets('unavailable share closes details and shows error', (
      tester,
    ) async {
      final placesRepo = _FakePlacesRepository();
      final appShare = _FakeAppShare()..result = AppShareResult.unavailable;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => PlaceDetailsSheet.show(
                context,
                place: _samplePlace(),
                repository: placesRepo,
                appShare: appShare,
              ),
              child: const Text('open'),
            ),
          ),
          placesRepo: placesRepo,
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(findAppSvg(Assets.icons.share));
      await tester.pumpAndSettle();

      expect(find.text('Could not share the place.'), findsOneWidget);
      expect(find.byType(PlaceDetailsSheet), findsNothing);
    });

    testWidgets('double tap while sharing opens only one platform sheet', (
      tester,
    ) async {
      final appShare = _FakeAppShare()..pending = Completer<AppShareResult>();
      await tester.pumpWidget(
        _wrap(PlaceDetailsSheet(place: _samplePlace()), appShare: appShare),
      );

      final shareIcon = findAppSvg(Assets.icons.share);
      await tester.tap(shareIcon);
      await tester.tap(shareIcon);
      await tester.pump();

      expect(appShare.messages, hasLength(1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      appShare.pending!.complete(AppShareResult.success);
      await tester.pumpAndSettle();

      expect(findAppSvg(Assets.icons.share), findsOneWidget);
    });

    testWidgets('shows description label above description', (tester) async {
      await tester.pumpWidget(_wrap(PlaceDetailsSheet(place: _samplePlace())));
      await tester.pump();

      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);
    });

    testWidgets('hides description label when description empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(PlaceDetailsSheet(place: _samplePlace(description: '   '))),
      );
      await tester.pump();

      expect(find.text('Description'), findsNothing);
    });

    testWidgets('shows selected types and hides unlabeled types catalog', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsSheet(
            place: _samplePlace(
              types: const [PlaceType.cafe, PlaceType.market],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Category'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('place-details-type-cafe')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('place-details-type-market')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('place-details-type-restaurant')),
        findsNothing,
      );
      expect(find.text('Select categories'), findsNothing);
    });

    testWidgets('omits types section when place has no types', (tester) async {
      await tester.pumpWidget(_wrap(PlaceDetailsSheet(place: _samplePlace())));
      await tester.pump();

      expect(find.text('Category'), findsNothing);
      expect(find.byType(PlaceTypeChip), findsNothing);
    });

    testWidgets('shows types even when description is empty', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsSheet(
            place: _samplePlace(
              description: '   ',
              types: const [PlaceType.lodging],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Description'), findsNothing);
      expect(find.text('Category'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('place-details-type-lodging')),
        findsOneWidget,
      );
    });

    testWidgets('shows report-status indicator when reported', (tester) async {
      await tester.pumpWidget(
        _wrap(PlaceDetailsSheet(place: _samplePlace(reportCount: 11))),
      );
      await tester.pump();

      expect(
        find.text(
          'Reports suggest this info may be outdated or this place may no longer accept transfers.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('accept transfers'), findsOneWidget);
      expect(
        tester
                .getTopLeft(
                  find.text(
                    'Reports suggest this info may be outdated or this place may no longer accept transfers.',
                  ),
                )
                .dy <
            tester.getTopLeft(find.text('Cafe La Habana')).dy,
        isTrue,
      );
      expect(findAppSvg(Assets.icons.info), findsNothing);
    });

    testWidgets('omits report-status indicator below threshold', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(PlaceDetailsSheet(place: _samplePlace(reportCount: 10))),
      );
      await tester.pump();

      expect(
        find.text(
          'Reports suggest this info may be outdated or this place may no longer accept transfers.',
        ),
        findsNothing,
      );
      expect(findAppSvg(Assets.icons.info), findsNothing);
    });

    testWidgets('show presents a full-width bottom sheet with drag handle', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => PlaceDetailsSheet.show(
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

      expect(find.byType(PlaceDetailsSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byKey(PlaceDetailsSheet.dragHandleKey), findsOneWidget);

      final sheetWidth = tester.getSize(find.byType(PlaceDetailsSheet)).width;
      expect(sheetWidth, closeTo(320, 0.5));
    });

    testWidgets('barrier tap dismisses the sheet', (tester) async {
      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => PlaceDetailsSheet.show(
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
      expect(find.byType(PlaceDetailsSheet), findsOneWidget);

      final sheetTop = tester.getTopLeft(find.byType(PlaceDetailsSheet)).dy;
      expect(sheetTop, greaterThan(40));
      final logicalSize =
          tester.view.physicalSize / tester.view.devicePixelRatio;
      await tester.tapAt(Offset(logicalSize.width / 2, 20));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailsSheet), findsNothing);
    });

    testWidgets('long description stays scrollable instead of overflowing', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final placesRepo = _FakePlacesRepository();
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => PlaceDetailsSheet.show(
                  context,
                  place: _samplePlace(description: 'A' * 2000),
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

      expect(tester.takeException(), isNull);
      expect(find.byType(PlaceDetailsSheet), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsWidgets);
      expect(find.text('Close'), findsOneWidget);
    });
  });
}

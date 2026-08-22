import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/presentation/place_form_sheet.dart';
import 'package:paga_aqui/features/map/presentation/place_type_chip.dart';
import 'package:paga_aqui/features/map/presentation/place_type_picker_sheet.dart';
import 'package:paga_aqui/features/profile/my_places/bloc/my_places_bloc.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _RecordingPlacesRepository implements PlacesRepository {
  _RecordingPlacesRepository({
    List<Place> cached = const [],
    this.insertErrorCode,
  }) : cached = List<Place>.from(cached);

  List<Place> cached;
  List<PlaceType>? lastInsertTypes;
  List<PlaceType>? lastUpdateTypes;
  final String? insertErrorCode;
  final _changes = StreamController<PlacesChange>.broadcast();
  int hideOwnedInCacheCalls = 0;
  String? lastHideOwnedUserId;
  int syncCalls = 0;

  Place _place({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    required List<PlaceType> types,
    String? createdBy,
  }) => Place(
    id: id,
    title: title,
    description: description,
    lat: lat,
    lng: lng,
    createdAt: DateTime.utc(2026, 1, 1),
    createdBy: createdBy,
    types: types,
  );

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => List<Place>.from(cached);

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) async {
    syncCalls++;
    return const UnionState.empty();
  }

  @override
  Future<UnionState<List<Place>>> fetchAll() async => const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    lastInsertTypes = types;
    final errorCode = insertErrorCode;
    if (errorCode != null) {
      return UnionState.error(code: errorCode, message: errorCode);
    }
    final place = _place(
      id: 'new',
      title: title,
      description: description,
      lat: lat,
      lng: lng,
      types: types,
    );
    cached = [...cached, place];
    _changes.add(PlacesChange.upserted(place: place));
    return UnionState.data(place);
  }

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    lastUpdateTypes = types;
    final place = _place(
      id: id,
      title: title,
      description: description,
      lat: lat,
      lng: lng,
      types: types,
      createdBy: 'user-1',
    );
    cached = [
      for (final p in cached)
        if (p.id != id) p,
      place,
    ];
    _changes.add(PlacesChange.upserted(place: place));
    return UnionState.data(place);
  }

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> report(String placeId) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<void> hideOwnedInCache(String userId) async {
    hideOwnedInCacheCalls++;
    lastHideOwnedUserId = userId;
  }
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.user});

  supabase.User? user;
  int signOutCalls = 0;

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
  Future<UnionState<bool>> signOut() async {
    signOutCalls++;
    user = null;
    return const UnionState.data(true);
  }

  @override
  Future<UnionState<bool>> deleteAccount({required bool hidePlaces}) async =>
      const UnionState.data(true);
}

supabase.User _authUser({String id = 'u1'}) => supabase.User(
  id: id,
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: DateTime.utc(2026, 1, 1).toIso8601String(),
  email: 'user@example.com',
);

Widget _app({
  required Widget Function(Widget child) wrap,
  required Widget home,
}) {
  return wrap(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        useMaterial3: true,
        extensions: const [AppColorScheme.light],
      ),
      home: home,
    ),
  );
}

Future<void> _openCreate(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _tapSave(WidgetTester tester) async {
  final save = find.text('Save');
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

Future<void> _openPicker(WidgetTester tester) async {
  final field = find.byKey(const Key('placeTypesSelectField'));
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
}

Future<void> _tapPickerType(WidgetTester tester, String wire) async {
  final chip = find.byKey(ValueKey('place-type-$wire'));
  await tester.scrollUntilVisible(
    chip,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

Future<void> _tapPickerDone(WidgetTester tester) async {
  await tester.tap(find.byKey(PlaceTypePickerSheet.doneButtonKey));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('create save without chips sends empty types', (tester) async {
    final repo = _RecordingPlacesRepository();
    final mapBloc = MapBloc(repo);
    addTearDown(mapBloc.close);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    expect(find.text('Select categories'), findsOneWidget);
    expect(
      find.text('Optional. Helps others find this place.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('place-type-cafe')), findsNothing);
    expect(find.byKey(const ValueKey('place-type-market')), findsNothing);
    expect(find.byType(PlaceTypeChip), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
    await _tapSave(tester);

    expect(repo.lastInsertTypes, isEmpty);
  });

  testWidgets('picker selection returns as preview chips and is saved', (
    tester,
  ) async {
    final repo = _RecordingPlacesRepository();
    final mapBloc = MapBloc(repo);
    addTearDown(mapBloc.close);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
    await _openPicker(tester);
    await _tapPickerType(tester, 'cafe');
    await _tapPickerType(tester, 'restaurant');
    await _tapPickerType(tester, 'market');
    await _tapPickerDone(tester);

    expect(find.text('Edit categories'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('place-type-preview-cafe')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('place-type-preview-restaurant')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('place-type-preview-market')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('place-type-cafe')), findsNothing);
    expect(find.byKey(const ValueKey('place-type-market')), findsNothing);

    await _tapSave(tester);

    expect(repo.lastInsertTypes, [
      PlaceType.restaurant,
      PlaceType.cafe,
      PlaceType.market,
    ]);
  });

  testWidgets('removing a preview chip can save an empty list', (tester) async {
    final repo = _RecordingPlacesRepository();
    final mapBloc = MapBloc(repo);
    addTearDown(mapBloc.close);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
    await _openPicker(tester);
    await _tapPickerType(tester, 'cafe');
    await _tapPickerDone(tester);

    await tester.tap(find.byTooltip('Remove Café'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaceTypeChip), findsNothing);
    expect(find.text('Select categories'), findsOneWidget);

    await _tapSave(tester);

    expect(repo.lastInsertTypes, isEmpty);
  });

  testWidgets('edit save keeps remaining types after removing one', (
    tester,
  ) async {
    final place = Place(
      id: '1',
      title: 'Old',
      description: 'd',
      lat: 23,
      lng: -82,
      createdAt: DateTime.utc(2026, 1, 1),
      createdBy: 'user-1',
      types: const [PlaceType.cafe, PlaceType.restaurant],
    );
    final repo = _RecordingPlacesRepository(cached: [place]);
    final myPlacesBloc = MyPlacesBloc(repository: repo, userId: 'user-1')
      ..add(const MyPlacesEvent.started());
    addTearDown(myPlacesBloc.close);
    await myPlacesBloc.stream.firstWhere((s) => s.places.length == 1);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: myPlacesBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => PlaceFormSheet.showEdit(context, place: place),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    expect(
      find.byKey(const ValueKey('place-type-preview-cafe')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('place-type-preview-restaurant')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('place-type-market')), findsNothing);

    await tester.tap(find.byTooltip('Remove Restaurant'));
    await tester.pumpAndSettle();
    await _tapSave(tester);

    expect(repo.lastUpdateTypes, [PlaceType.cafe]);
  });

  testWidgets('Done without picking keeps empty types on save', (tester) async {
    final repo = _RecordingPlacesRepository();
    final mapBloc = MapBloc(repo);
    addTearDown(mapBloc.close);

    await tester.pumpWidget(
      _app(
        wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await _openCreate(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
    await _openPicker(tester);
    await _tapPickerDone(tester);
    expect(find.byType(PlaceTypeChip), findsNothing);
    await _tapSave(tester);

    expect(repo.lastInsertTypes, isEmpty);
  });

  testWidgets(
    'content blocked title shows title field error only',
    (tester) async {
      final repo = _RecordingPlacesRepository(
        insertErrorCode: AppError.contentBlockedTitle.code,
      );
      final mapBloc = MapBloc(repo);
      addTearDown(mapBloc.close);

      await tester.pumpWidget(
        _app(
          wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await _openCreate(tester);
      await tester.enterText(find.byType(TextFormField).first, 'puta');
      await _tapSave(tester);

      expect(find.text('Title not allowed.'), findsOneWidget);
      expect(find.text('Description not allowed.'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Save'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
      await tester.pumpAndSettle();
      expect(find.text('Title not allowed.'), findsNothing);
    },
  );

  testWidgets(
    'content blocked description shows description field error only',
    (tester) async {
      final repo = _RecordingPlacesRepository(
        insertErrorCode: AppError.contentBlockedDescription.code,
      );
      final mapBloc = MapBloc(repo);
      addTearDown(mapBloc.close);

      await tester.pumpWidget(
        _app(
          wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await _openCreate(tester);
      await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
      await tester.enterText(find.byType(TextFormField).at(1), 'puta');
      await _tapSave(tester);

      expect(find.text('Description not allowed.'), findsOneWidget);
      expect(find.text('Title not allowed.'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);

      await tester.enterText(find.byType(TextFormField).at(1), 'ok desc');
      await tester.pumpAndSettle();
      expect(find.text('Description not allowed.'), findsNothing);
    },
  );

  testWidgets(
    'content blocked both shows errors on title and description fields',
    (tester) async {
      final repo = _RecordingPlacesRepository(
        insertErrorCode: AppError.contentBlockedBoth.code,
      );
      final mapBloc = MapBloc(repo);
      addTearDown(mapBloc.close);

      await tester.pumpWidget(
        _app(
          wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await _openCreate(tester);
      await tester.enterText(find.byType(TextFormField).first, 'puta');
      await tester.enterText(find.byType(TextFormField).at(1), 'puta');
      await _tapSave(tester);

      expect(find.text('Title not allowed.'), findsOneWidget);
      expect(find.text('Description not allowed.'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets(
    'non-moderation save error still uses snackbar',
    (tester) async {
      final repo = _RecordingPlacesRepository(
        insertErrorCode: AppError.networkFailed.code,
      );
      final mapBloc = MapBloc(repo);
      addTearDown(mapBloc.close);

      await tester.pumpWidget(
        _app(
          wrap: (child) => BlocProvider.value(value: mapBloc, child: child),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await _openCreate(tester);
      await tester.enterText(find.byType(TextFormField).first, 'Cafe Havana');
      await _tapSave(tester);

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Title not allowed.'), findsNothing);
      expect(find.text('Description not allowed.'), findsNothing);
    },
  );

  testWidgets(
    'user_banned goes to map cleanup: hide owned, sync, sign out, snackbar',
    (tester) async {
      final placesRepo = _RecordingPlacesRepository(
        insertErrorCode: AppError.userBanned.code,
      );
      final authRepo = _FakeAuthRepository(user: _authUser(id: 'banned-user'));
      final mapBloc = MapBloc(placesRepo);
      final authBloc = AuthBloc(authRepo, placesRepository: placesRepo)
        ..add(const AuthEvent.started());
      addTearDown(mapBloc.close);
      addTearDown(authBloc.close);
      await authBloc.stream.firstWhere((s) => s.isAuthenticated);

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    PlaceFormSheet.showCreate(context, lat: 23.1, lng: -82.4),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(
            path: MapRoute.path,
            builder: (context, state) => const Scaffold(body: Text('map')),
          ),
        ],
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: mapBloc),
            BlocProvider.value(value: authBloc),
          ],
          child: MaterialApp.router(
            locale: const Locale('en'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData(
              useMaterial3: true,
              extensions: const [AppColorScheme.light],
            ),
            routerConfig: router,
          ),
        ),
      );

      await _openCreate(tester);
      await tester.enterText(find.byType(TextFormField).first, 'bad title');
      await _tapSave(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Save'), findsNothing);
      expect(placesRepo.hideOwnedInCacheCalls, 1);
      expect(placesRepo.lastHideOwnedUserId, 'banned-user');
      expect(placesRepo.syncCalls, greaterThanOrEqualTo(1));
      expect(authRepo.signOutCalls, 1);
      expect(authBloc.state.isAuthenticated, isFalse);
      expect(router.state.uri.path, MapRoute.path);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.text('Your account has been banned from our platform.'),
        findsOneWidget,
      );
    },
  );
}

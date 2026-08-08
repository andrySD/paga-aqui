import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/favorites/favorites_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/favorites/bloc/favorites_bloc.dart';
import 'package:paga_aqui/features/map/presentation/place_details_dialog.dart';
import 'package:paga_aqui/features/map/presentation/place_marker.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

Place _samplePlace({
  String title = 'Cafe La Habana',
  String description = 'Accepts transfers until 8pm',
}) {
  return Place(
    id: 'p1',
    title: title,
    description: description,
    lat: 23.1,
    lng: -82.4,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

class _FakeAuthRepository implements AuthRepository {
  @override
  supabase.Session? get currentSession => null;

  @override
  supabase.User? get currentUser => null;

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
  ) async =>
      const UnionState.empty();
}

class _FakePlacesRepository implements PlacesRepository {
  final _changes = StreamController<PlacesChange>.broadcast();

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => const [];

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> fetchAll() async =>
      const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  void dispose() => _changes.close();
}

Widget _wrap(Widget child) {
  final placesRepo = _FakePlacesRepository();
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => AuthBloc(_FakeAuthRepository())
          ..add(const AuthEvent.started()),
      ),
      BlocProvider(
        create: (_) => FavoritesBloc(
          repository: _FakeFavoritesRepository(),
          placesRepository: placesRepo,
        ),
      ),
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

    testWidgets('tap opens place details dialog', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlaceMarker(
            place: _samplePlace(),
            markerColor: AppColorScheme.light.markerColor,
          ),
        ),
      );

      await tester.tap(find.byType(PlaceMarker));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailsDialog), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });
  });

  group('PlaceDetailsDialog', () {
    testWidgets('shows title and description then closes', (tester) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => PlaceDetailsDialog.show(
                  context,
                  place: _samplePlace(),
                ),
                child: const Text('open'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.text('Accepts transfers until 8pm'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailsDialog), findsNothing);
    });

    testWidgets('omits empty description', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PlaceDetailsDialog(
            place: _samplePlace(description: '   '),
          ),
        ),
      );

      expect(find.text('Cafe La Habana'), findsOneWidget);
      expect(find.text('   '), findsNothing);
    });
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/l10n/app_locale.dart';
import 'package:paga_aqui/core/l10n/locale_cubit.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/theme/theme_cubit.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/providers/locale/locale_local_cache.dart';
import 'package:paga_aqui/data/providers/theme/theme_local_cache.dart';
import 'package:paga_aqui/data/repositories/auth/auth_repository.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/app/widgets/attention_badge.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/profile/bloc/creator_alerts_cubit.dart';
import 'package:paga_aqui/features/profile/contact/contact_us_links.dart';
import 'package:paga_aqui/features/profile/presentation/profile_page.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    this.user,
    this.signOutDelay,
    this.deleteAccountDelay,
    this.deleteAccountResult = const UnionState.data(true),
  });

  supabase.User? user;
  Completer<UnionState<bool>>? signOutDelay;
  Completer<UnionState<bool>>? deleteAccountDelay;
  UnionState<bool> deleteAccountResult;
  int signOutCalls = 0;
  int deleteAccountCalls = 0;
  bool? lastHidePlaces;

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
    if (signOutDelay != null) return signOutDelay!.future;
    return const UnionState.data(true);
  }

  @override
  Future<UnionState<bool>> deleteAccount({required bool hidePlaces}) async {
    deleteAccountCalls++;
    lastHidePlaces = hidePlaces;
    if (deleteAccountDelay != null) return deleteAccountDelay!.future;
    return deleteAccountResult;
  }
}

class _FakePlacesRepository implements PlacesRepository {
  _FakePlacesRepository([List<Place>? cached]) : cached = cached ?? const [];

  List<Place> cached;
  final _changes = StreamController<PlacesChange>.broadcast();

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => List<Place>.from(cached);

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
  Future<UnionState<Place>> report(String placeId) async =>
      const UnionState.error(code: 'unused', message: '');

  int hideOwnedInCacheCalls = 0;
  String? lastHideOwnedUserId;

  @override
  Future<void> hideOwnedInCache(String userId) async {
    hideOwnedInCacheCalls++;
    lastHideOwnedUserId = userId;
  }

  void dispose() => _changes.close();
}

supabase.User _user({String id = 'u1', String? email = 'user@example.com'}) =>
    supabase.User(
      id: id,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: DateTime.utc(2026, 1, 1).toIso8601String(),
      email: email,
    );

Place _place({int reportCount = 11}) => Place(
  id: 'p1',
  title: 'Cafe',
  description: '',
  lat: 23,
  lng: -82,
  createdAt: DateTime.utc(2026, 1, 1),
  createdBy: 'u1',
  reportCount: reportCount,
);

const _optionKeys = [
  Key('profileMyPlaces'),
  Key('profileContact'),
  Key('profileChangeLanguage'),
  Key('profileSetTheme'),
  Key('profileDeleteAccount'),
];

class _FakeUrlLauncher implements AppUrlLauncher {
  final launched = <Uri>[];

  @override
  Future<bool> canLaunch(Uri uri) async => true;

  @override
  Future<bool> launch(Uri uri) async {
    launched.add(uri);
    return true;
  }
}

late LocaleLocalCache localeCache;
late ThemeLocalCache themeCache;

Finder _deleteAccountConfirmButton(AppLocalizations l10n) {
  return find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(
      FilledButton,
      l10n.profileDeleteAccountConfirmAction,
    ),
  );
}

Widget _wrap({
  required AuthRepository authRepo,
  PlacesRepository? placesRepo,
  AppUrlLauncher? urlLauncher,
  Locale? locale = const Locale('en'),
}) {
  final places = placesRepo ?? _FakePlacesRepository();
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            AuthBloc(authRepo, placesRepository: places)
              ..add(const AuthEvent.started()),
      ),
      BlocProvider(create: (_) => CreatorAlertsCubit(places)),
      BlocProvider(create: (_) => LocaleCubit(localeCache)),
      BlocProvider(create: (_) => ThemeCubit(themeCache)),
    ],
    child: BlocBuilder<LocaleCubit, LocaleState>(
      builder: (context, localeState) {
        return BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              locale: localeState.overrideLocale ?? locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              localeListResolutionCallback: resolveAppLocale,
              localeResolutionCallback: (resolved, supportedLocales) =>
                  resolveAppLocale(
                    resolved != null ? [resolved] : null,
                    supportedLocales,
                  ),
              supportedLocales: AppLocalizations.supportedLocales,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: AppColorScheme.light.markerColor,
                ),
                extensions: const [AppColorScheme.light],
              ),
              darkTheme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: AppColorScheme.dark.markerColor,
                  brightness: Brightness.dark,
                ),
                extensions: const [AppColorScheme.dark],
              ),
              themeMode: themeState.overrideMode ?? ThemeMode.system,
              home: ProfilePage(urlLauncher: urlLauncher ?? _FakeUrlLauncher()),
            );
          },
        );
      },
    ),
  );
}

Future<AppLocalizations> _l10n([Locale locale = const Locale('en')]) {
  return AppLocalizations.delegate.load(locale);
}

Finder _findProfileSvg(SvgGenImage asset) {
  return find.byWidgetPredicate(
    (widget) => widget is AppSvgIcon && widget.asset.path == asset.path,
  );
}

Finder _signOutConfirmButton(AppLocalizations l10n) {
  return find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(FilledButton, l10n.authSignOut),
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    localeCache = LocaleLocalCache(
      prefs: await SharedPreferences.getInstance(),
    );
    themeCache = ThemeLocalCache(prefs: await SharedPreferences.getInstance());
  });

  testWidgets('signed-out profile hides account options and sign-out', (
    tester,
  ) async {
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(authRepo: _FakeAuthRepository()));
    await tester.pump();

    expect(find.text(l10n.profileSignInPrompt), findsOneWidget);
    expect(find.text(l10n.authSignInTitle), findsOneWidget);
    expect(find.text(l10n.authSignOut), findsNothing);
    expect(find.text(l10n.profileContact), findsNothing);
    expect(find.text('pagaaqui.app@gmail.com'), findsNothing);
    expect(find.text(l10n.profileChangeLanguage), findsNothing);
    expect(find.text(l10n.profileChangeToDark), findsNothing);
    expect(find.text(l10n.profileChangeToLight), findsNothing);
    expect(find.text(l10n.profileDeleteAccount), findsNothing);
    expect(find.text(l10n.profileMyPlaces), findsNothing);
    for (final key in _optionKeys) {
      expect(find.byKey(key), findsNothing);
    }
  });

  testWidgets(
    'signed-in profile shows contact us, language, theme, delete, then sign-out',
    (tester) async {
      final l10n = await _l10n();
      await tester.pumpWidget(
        _wrap(authRepo: _FakeAuthRepository(user: _user())),
      );
      await tester.pump();

      expect(find.text('user@example.com'), findsOneWidget);
      expect(find.text(l10n.profileMyPlaces), findsOneWidget);
      expect(find.text(l10n.profileContact), findsOneWidget);
      expect(find.text('pagaaqui.app@gmail.com'), findsNothing);
      expect(find.text(l10n.profileChangeLanguage), findsOneWidget);
      expect(find.text(l10n.profileChangeToDark), findsOneWidget);
      expect(find.text(l10n.profileDeleteAccount), findsOneWidget);
      expect(find.text(l10n.authSignOut), findsOneWidget);

      final myPlacesY = tester
          .getTopLeft(find.byKey(const Key('profileMyPlaces')))
          .dy;
      final contactY = tester
          .getTopLeft(find.byKey(const Key('profileContact')))
          .dy;
      final languageY = tester
          .getTopLeft(find.byKey(const Key('profileChangeLanguage')))
          .dy;
      final themeY = tester
          .getTopLeft(find.byKey(const Key('profileSetTheme')))
          .dy;
      final deleteY = tester
          .getTopLeft(find.byKey(const Key('profileDeleteAccount')))
          .dy;
      final signOutY = tester.getTopLeft(find.byType(PrimaryButton)).dy;

      expect(contactY, greaterThan(myPlacesY));
      expect(languageY, greaterThan(contactY));
      expect(themeY, greaterThan(languageY));
      expect(deleteY, greaterThan(themeY));
      expect(signOutY, greaterThan(deleteY));
    },
  );

  testWidgets('each profile option has a trailing navigation icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(authRepo: _FakeAuthRepository(user: _user())),
    );
    await tester.pump();

    expect(
      find.descendant(
        of: find.byKey(const Key('profileMyPlaces')),
        matching: _findProfileSvg(Assets.icons.profileChevronRight),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('profileContact')),
        matching: _findProfileSvg(Assets.icons.profileChevronRight),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('profileDeleteAccount')),
        matching: _findProfileSvg(Assets.icons.profileChevronRight),
      ),
      findsOneWidget,
    );
  });

  testWidgets('profile leading icons use distinct rounded outline assets', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(authRepo: _FakeAuthRepository(user: _user())),
    );
    await tester.pump();

    expect(find.byKey(const Key('profilePersonIcon')), findsOneWidget);
    expect(find.byKey(const Key('profileMyPlacesIcon')), findsOneWidget);
    expect(find.byKey(const Key('profileContactIcon')), findsOneWidget);
    expect(find.byKey(const Key('profileChangeLanguageIcon')), findsOneWidget);
    expect(find.byKey(const Key('profileSetThemeIcon')), findsOneWidget);
    expect(find.byKey(const Key('profileDeleteAccountIcon')), findsOneWidget);

    expect(find.byIcon(Icons.person), findsNothing);
    expect(find.byIcon(Icons.place_outlined), findsNothing);
    expect(find.byIcon(Icons.language), findsNothing);
    expect(find.byIcon(Icons.palette_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('delete cancel leaves the account unchanged', (tester) async {
    final authRepo = _FakeAuthRepository(user: _user());
    final placesRepo = _FakePlacesRepository();
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(authRepo: authRepo, placesRepo: placesRepo));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileDeleteAccount')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileDeleteAccountConfirmTitle), findsOneWidget);
    expect(find.text(l10n.profileDeleteAccountConfirmMessage), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.text(l10n.profileDeleteAccountConfirmTitle))
          .textAlign,
      TextAlign.center,
    );
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(const Key('profileDeleteAccountHidePlaces')),
          )
          .value,
      isFalse,
    );

    await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
    await tester.pumpAndSettle();

    expect(authRepo.deleteAccountCalls, 0);
    expect(authRepo.signOutCalls, 0);
    expect(placesRepo.hideOwnedInCacheCalls, 0);
    expect(find.text(l10n.profileDeleteAccountConfirmTitle), findsNothing);
    expect(find.text('user@example.com'), findsOneWidget);
  });

  testWidgets('delete barrier dismiss leaves the account unchanged', (
    tester,
  ) async {
    final authRepo = _FakeAuthRepository(user: _user());
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(authRepo: authRepo));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileDeleteAccount')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileDeleteAccountConfirmTitle), findsOneWidget);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    expect(authRepo.deleteAccountCalls, 0);
    expect(find.text(l10n.profileDeleteAccountConfirmTitle), findsNothing);
    expect(find.text('user@example.com'), findsOneWidget);
  });

  testWidgets(
    'delete confirm without checkbox keeps places and signs the user out',
    (tester) async {
      final authRepo = _FakeAuthRepository(user: _user());
      final placesRepo = _FakePlacesRepository();
      final l10n = await _l10n();
      await tester.pumpWidget(
        _wrap(authRepo: authRepo, placesRepo: placesRepo),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('profileDeleteAccount')));
      await tester.pumpAndSettle();
      await tester.tap(_deleteAccountConfirmButton(l10n));
      await tester.pumpAndSettle();

      expect(authRepo.deleteAccountCalls, 1);
      expect(authRepo.lastHidePlaces, isFalse);
      expect(placesRepo.hideOwnedInCacheCalls, 0);
      expect(find.text(l10n.profileSignInPrompt), findsOneWidget);
      expect(find.byKey(const Key('profileDeleteAccount')), findsNothing);
    },
  );

  testWidgets(
    'delete confirm with checkbox soft-hides owned places then signs out',
    (tester) async {
      final authRepo = _FakeAuthRepository(user: _user());
      final placesRepo = _FakePlacesRepository();
      final l10n = await _l10n();
      await tester.pumpWidget(
        _wrap(authRepo: authRepo, placesRepo: placesRepo),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('profileDeleteAccount')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profileDeleteAccountHidePlaces')));
      await tester.pump();
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(const Key('profileDeleteAccountHidePlaces')),
            )
            .value,
        isTrue,
      );

      await tester.tap(_deleteAccountConfirmButton(l10n));
      await tester.pumpAndSettle();

      expect(authRepo.deleteAccountCalls, 1);
      expect(authRepo.lastHidePlaces, isTrue);
      expect(placesRepo.hideOwnedInCacheCalls, 1);
      expect(placesRepo.lastHideOwnedUserId, 'u1');
      expect(find.text(l10n.profileSignInPrompt), findsOneWidget);
    },
  );

  testWidgets(
    'double-tap delete before confirm shows one dialog and does not delete',
    (tester) async {
      final authRepo = _FakeAuthRepository(user: _user());
      final l10n = await _l10n();
      await tester.pumpWidget(_wrap(authRepo: authRepo));
      await tester.pump();

      await tester.tap(find.byKey(const Key('profileDeleteAccount')));
      await tester.tap(
        find.byKey(const Key('profileDeleteAccount')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.profileDeleteAccountConfirmTitle), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(authRepo.deleteAccountCalls, 0);

      await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
      await tester.pumpAndSettle();
      expect(authRepo.deleteAccountCalls, 0);
    },
  );

  testWidgets('spanish delete dialog uses localized copy', (tester) async {
    const locale = Locale('es');
    final l10n = await _l10n(locale);
    final l10nEn = await _l10n();
    await tester.pumpWidget(
      _wrap(
        authRepo: _FakeAuthRepository(user: _user()),
        locale: locale,
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileDeleteAccount')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileDeleteAccountConfirmTitle), findsOneWidget);
    expect(find.text(l10n.profileDeleteAccountConfirmMessage), findsOneWidget);
    expect(
      find.text(l10n.profileDeleteAccountAlsoRemovePlaces),
      findsOneWidget,
    );
    expect(_deleteAccountConfirmButton(l10n), findsOneWidget);
    expect(find.text(l10nEn.profileDeleteAccountConfirmTitle), findsNothing);
    expect(find.text('Delete account?'), findsNothing);
  });

  testWidgets('delete in flight shows loading and ignores extra taps', (
    tester,
  ) async {
    final delay = Completer<UnionState<bool>>();
    final authRepo = _FakeAuthRepository(
      user: _user(),
      deleteAccountDelay: delay,
    );
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(authRepo: authRepo));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileDeleteAccount')));
    await tester.pumpAndSettle();
    await tester.tap(_deleteAccountConfirmButton(l10n));
    await tester.pump();

    expect(authRepo.deleteAccountCalls, 1);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, l10n.cancel))
          .onPressed,
      isNull,
    );

    await tester.tap(find.byType(PrimaryButton), warnIfMissed: false);
    await tester.pump();
    expect(authRepo.signOutCalls, 0);
    expect(authRepo.deleteAccountCalls, 1);

    delay.complete(const UnionState.data(true));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileSignInPrompt), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('delete network failure keeps the account signed in', (
    tester,
  ) async {
    final authRepo = _FakeAuthRepository(
      user: _user(),
      deleteAccountResult: const UnionState.error(
        code: 'network-request-failed',
      ),
    );
    final placesRepo = _FakePlacesRepository();
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(authRepo: authRepo, placesRepo: placesRepo));
    await tester.pump();

    await tester.tap(find.byKey(const Key('profileDeleteAccount')));
    await tester.pumpAndSettle();
    await tester.tap(_deleteAccountConfirmButton(l10n));
    await tester.pumpAndSettle();

    expect(authRepo.deleteAccountCalls, 1);
    expect(placesRepo.hideOwnedInCacheCalls, 0);
    expect(find.text(l10n.errorNetworkFailed), findsOneWidget);
    expect(find.text(l10n.profileDeleteAccountConfirmTitle), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
  });

  testWidgets('tapping change language flips es and en without signing out', (
    tester,
  ) async {
    final authRepo = _FakeAuthRepository(user: _user());
    final l10nEn = await _l10n();
    final l10nEs = await _l10n(const Locale('es'));
    await tester.pumpWidget(_wrap(authRepo: authRepo));
    await tester.pump();

    expect(find.text(l10nEn.profileChangeLanguage), findsOneWidget);
    expect(find.text(l10nEs.profileChangeLanguage), findsNothing);

    await tester.tap(find.byKey(const Key('profileChangeLanguage')));
    await tester.pumpAndSettle();

    expect(find.text(l10nEs.profileChangeLanguage), findsOneWidget);
    expect(find.text(l10nEn.profileChangeLanguage), findsNothing);
    expect(authRepo.signOutCalls, 0);
    expect(localeCache.read(), const Locale('es'));

    await tester.tap(find.byKey(const Key('profileChangeLanguage')));
    await tester.pumpAndSettle();

    expect(find.text(l10nEn.profileChangeLanguage), findsOneWidget);
    expect(find.text(l10nEs.profileChangeLanguage), findsNothing);
    expect(authRepo.signOutCalls, 0);
    expect(localeCache.read(), const Locale('en'));
  });

  testWidgets('tapping set theme flips light and dark without signing out', (
    tester,
  ) async {
    final authRepo = _FakeAuthRepository(user: _user());
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(authRepo: authRepo));
    await tester.pump();

    expect(find.text(l10n.profileChangeToDark), findsOneWidget);
    expect(find.text(l10n.profileChangeToLight), findsNothing);

    await tester.tap(find.byKey(const Key('profileSetTheme')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileChangeToLight), findsOneWidget);
    expect(find.text(l10n.profileChangeToDark), findsNothing);
    expect(authRepo.signOutCalls, 0);
    expect(themeCache.read(), ThemeMode.dark);

    await tester.tap(find.byKey(const Key('profileSetTheme')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileChangeToDark), findsOneWidget);
    expect(find.text(l10n.profileChangeToLight), findsNothing);
    expect(authRepo.signOutCalls, 0);
    expect(themeCache.read(), ThemeMode.light);
  });

  testWidgets(
    'contact expands on profile and launches mailto without signing out',
    (tester) async {
      final authRepo = _FakeAuthRepository(user: _user());
      final launcher = _FakeUrlLauncher();
      final l10n = await _l10n();
      await tester.pumpWidget(_wrap(authRepo: authRepo, urlLauncher: launcher));
      await tester.pump();

      await tester.tap(find.byKey(const Key('profileContact')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.profileContactEmail), findsOneWidget);
      expect(find.text(l10n.profileContactWhatsApp), findsOneWidget);
      expect(find.text(l10n.profileContactFacebook), findsOneWidget);
      expect(find.text(ContactUsLinks.email), findsNothing);

      await tester.tap(find.byKey(const Key('profileContactEmail')));
      await tester.pumpAndSettle();

      expect(launcher.launched, [ContactUsLinks.emailUri]);
      expect(authRepo.signOutCalls, 0);
      expect(find.byType(ProfilePage), findsOneWidget);
    },
  );

  testWidgets('spanish locale uses localized option labels', (tester) async {
    const locale = Locale('es');
    final l10n = await _l10n(locale);
    await tester.pumpWidget(
      _wrap(
        authRepo: _FakeAuthRepository(user: _user()),
        locale: locale,
      ),
    );
    await tester.pump();

    expect(find.text(l10n.profileContact), findsOneWidget);
    expect(find.text(l10n.profileChangeLanguage), findsOneWidget);
    expect(find.text(l10n.profileChangeToDark), findsOneWidget);
    expect(find.text(l10n.profileDeleteAccount), findsOneWidget);
    expect(find.text('Contact us'), findsNothing);
    expect(find.text('Change to Spanish'), findsNothing);
    expect(find.text('Change to dark'), findsNothing);
    expect(find.text('Delete account'), findsNothing);
    expect(find.text('pagaaqui.app@gmail.com'), findsNothing);
  });

  testWidgets('empty user email still shows options without contact address', (
    tester,
  ) async {
    final l10n = await _l10n();
    await tester.pumpWidget(
      _wrap(authRepo: _FakeAuthRepository(user: _user(email: null))),
    );
    await tester.pump();

    expect(find.text(l10n.profileContact), findsOneWidget);
    expect(find.text('pagaaqui.app@gmail.com'), findsNothing);
    expect(find.byKey(const Key('profileDeleteAccount')), findsOneWidget);
    expect(find.text(l10n.authSignOut), findsOneWidget);
  });

  testWidgets('sign-out cancel leaves the session unchanged', (tester) async {
    final authRepo = _FakeAuthRepository(user: _user());
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(authRepo: authRepo));
    await tester.pump();

    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.authSignOutConfirmTitle), findsOneWidget);
    expect(find.text(l10n.authSignOutConfirmMessage), findsOneWidget);
    expect(
      tester.widget<Text>(find.text(l10n.authSignOutConfirmTitle)).textAlign,
      TextAlign.center,
    );
    await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
    await tester.pumpAndSettle();

    expect(authRepo.signOutCalls, 0);
    expect(find.text(l10n.authSignOutConfirmTitle), findsNothing);
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
    expect(find.byType(PrimaryButton), findsOneWidget);
  });

  testWidgets('sign-out barrier dismiss leaves the session unchanged', (
    tester,
  ) async {
    final authRepo = _FakeAuthRepository(user: _user());
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(authRepo: authRepo));
    await tester.pump();

    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.authSignOutConfirmTitle), findsOneWidget);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    expect(authRepo.signOutCalls, 0);
    expect(find.text(l10n.authSignOutConfirmTitle), findsNothing);
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
  });

  testWidgets('sign-out confirm ends the session', (tester) async {
    final authRepo = _FakeAuthRepository(user: _user());
    final l10n = await _l10n();
    await tester.pumpWidget(_wrap(authRepo: authRepo));
    await tester.pump();

    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    await tester.tap(_signOutConfirmButton(l10n));
    await tester.pumpAndSettle();

    expect(authRepo.signOutCalls, 1);
    expect(find.text(l10n.profileSignInPrompt), findsOneWidget);
    expect(find.text(l10n.authSignInTitle), findsOneWidget);
    expect(find.text(l10n.authSignOut), findsNothing);
    expect(find.byKey(const Key('profileContact')), findsNothing);
  });

  testWidgets(
    'double-tap sign-out before confirm shows one dialog and does not sign out',
    (tester) async {
      final authRepo = _FakeAuthRepository(user: _user());
      final l10n = await _l10n();
      await tester.pumpWidget(_wrap(authRepo: authRepo));
      await tester.pump();

      await tester.tap(find.byType(PrimaryButton));
      await tester.tap(find.byType(PrimaryButton), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text(l10n.authSignOutConfirmTitle), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(authRepo.signOutCalls, 0);

      await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
      await tester.pumpAndSettle();

      expect(authRepo.signOutCalls, 0);
      expect(find.text(l10n.authSignOutConfirmTitle), findsNothing);
    },
  );

  testWidgets('spanish sign-out dialog uses localized copy', (tester) async {
    const locale = Locale('es');
    final l10n = await _l10n(locale);
    final l10nEn = await _l10n();
    await tester.pumpWidget(
      _wrap(
        authRepo: _FakeAuthRepository(user: _user()),
        locale: locale,
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.authSignOutConfirmTitle), findsOneWidget);
    expect(find.text(l10n.authSignOutConfirmMessage), findsOneWidget);
    expect(find.widgetWithText(TextButton, l10n.cancel), findsOneWidget);
    expect(_signOutConfirmButton(l10n), findsOneWidget);
    expect(find.text(l10nEn.authSignOutConfirmTitle), findsNothing);
    expect(find.text(l10nEn.authSignOutConfirmMessage), findsNothing);
    expect(find.text('Sign out?'), findsNothing);
    expect(find.text('Cancel'), findsNothing);
  });

  testWidgets(
    'sign-out in flight keeps options visible and ignores extra taps',
    (tester) async {
      final delay = Completer<UnionState<bool>>();
      final authRepo = _FakeAuthRepository(user: _user(), signOutDelay: delay);
      final l10n = await _l10n();
      await tester.pumpWidget(_wrap(authRepo: authRepo));
      await tester.pump();

      await tester.tap(find.byType(PrimaryButton));
      await tester.pumpAndSettle();

      await tester.tap(_signOutConfirmButton(l10n));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(authRepo.signOutCalls, 1);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<PrimaryButton>(find.byType(PrimaryButton)).isLoading,
        isTrue,
      );
      expect(find.byKey(const Key('profileContact')), findsOneWidget);
      expect(find.byKey(const Key('profileDeleteAccount')), findsOneWidget);

      await tester.tap(find.byKey(const Key('profileDeleteAccount')));
      await tester.tap(find.byKey(const Key('profileContact')));
      await tester.pump();
      expect(authRepo.signOutCalls, 1);
      expect(find.byType(AlertDialog), findsNothing);

      delay.complete(const UnionState.data(true));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profileContact')), findsNothing);
      expect(find.text(l10n.profileSignInPrompt), findsOneWidget);
      expect(find.text(l10n.authSignOut), findsNothing);
    },
  );

  testWidgets(
    'attention badge on my places does not drop the trailing chevron',
    (tester) async {
      final placesRepo = _FakePlacesRepository([_place()]);
      await tester.pumpWidget(
        _wrap(
          authRepo: _FakeAuthRepository(user: _user()),
          placesRepo: placesRepo,
        ),
      );
      await tester.pump();

      final cubit = tester
          .element(find.byType(ProfilePage))
          .read<CreatorAlertsCubit>();
      cubit.authChanged(userId: 'u1');
      await tester.pump();

      expect(
        find.descendant(
          of: find.byKey(const Key('profileMyPlaces')),
          matching: find.byType(AttentionBadge),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('profileMyPlaces')),
          matching: _findProfileSvg(Assets.icons.profileChevronRight),
        ),
        findsOneWidget,
      );
      placesRepo.dispose();
    },
  );
}

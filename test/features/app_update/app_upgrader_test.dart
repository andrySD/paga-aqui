import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:paga_aqui/core/env/app_env.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/app_update/app_upgrade_alert.dart';
import 'package:paga_aqui/features/app_update/app_upgrader.dart';
import 'package:paga_aqui/features/app_update/app_upgrader_messages.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upgrader/upgrader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const env = AppEnv(
    supabaseUrl: 'https://example.supabase.co',
    supabaseAnonKey: 'anon',
    googleWebClientId: '',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Upgrader.clearSavedSettings();
  });

  PackageInfo packageInfo({String version = '0.1.0'}) {
    return PackageInfo(
      appName: 'Paga Aquí',
      packageName: 'com.asddev.paga_aqui',
      version: version,
      buildNumber: '1',
    );
  }

  MockClient clientReturning(String body, {int statusCode = 200}) {
    return MockClient((request) async {
      final url = request.url.toString();
      if (url.contains('play.google.com')) {
        fail('Play Store must never be queried, got: $url');
      }
      return http.Response.bytes(
        utf8.encode(body),
        statusCode,
        headers: {'content-type': 'application/xml; charset=utf-8'},
      );
    });
  }

  MockClient recordingClient(String body, List<String> requestedUrls) {
    return MockClient((request) async {
      requestedUrls.add(request.url.toString());
      return http.Response.bytes(
        utf8.encode(body),
        200,
        headers: {'content-type': 'application/xml; charset=utf-8'},
      );
    });
  }

  Future<Upgrader> readyUpgrader({
    required String fixtureXml,
    String installed = '0.1.0',
    int statusCode = 200,
  }) async {
    final upgrader = createAppUpgrader(
      env: env,
      client: clientReturning(fixtureXml, statusCode: statusCode),
      upgraderOS: MockUpgraderOS(android: true),
    );
    upgrader.installPackageInfo(packageInfo: packageInfo(version: installed));
    expect(await upgrader.initialize(), isTrue);
    return upgrader;
  }

  test('appcastUrl is derived from SUPABASE_URL', () {
    expect(
      env.appcastUrl,
      startsWith(
        'https://example.supabase.co/storage/v1/object/public/app-public/appcast.xml?v=',
      ),
    );
    expect(
      const AppEnv(
        supabaseUrl: 'https://example.supabase.co/',
        supabaseAnonKey: 'anon',
        googleWebClientId: '',
      ).appcastUrl,
      startsWith(
        'https://example.supabase.co/storage/v1/object/public/app-public/appcast.xml?v=',
      ),
    );
  });

  test('Android store controller is Appcast only (never Play)', () {
    final upgrader = createAppUpgrader(
      env: env,
      upgraderOS: MockUpgraderOS(android: true),
    );
    expect(
      upgrader.storeController.getUpgraderStore(MockUpgraderOS(android: true)),
      isA<UpgraderAppcastStore>(),
    );
    expect(
      upgrader.storeController.getUpgraderStore(MockUpgraderOS(ios: true)),
      isNull,
    );
  });

  test('no alert when current version is up to date', () async {
    final upgrader = await readyUpgrader(
      fixtureXml: _readFixture('current.xml'),
    );
    expect(upgrader.isUpdateAvailable(), isFalse);
    expect(upgrader.shouldDisplayUpgrade(), isFalse);
    expect(upgrader.blocked(), isFalse);
  });

  test('optional update when newer without critical tag', () async {
    final upgrader = await readyUpgrader(
      fixtureXml: _readFixture('optional.xml'),
    );
    expect(upgrader.isUpdateAvailable(), isTrue);
    expect(upgrader.shouldDisplayUpgrade(), isTrue);
    expect(upgrader.blocked(), isFalse);
    expect(upgrader.versionInfo?.isCriticalUpdate, isNot(isTrue));
    expect(
      upgrader.versionInfo?.appStoreListingURL,
      'https://www.apklis.cu/application/com.asddev.paga_aqui',
    );
  });

  test('critical update blocks Ignore/Later path', () async {
    final upgrader = await readyUpgrader(
      fixtureXml: _readFixture('critical.xml'),
    );
    expect(upgrader.isUpdateAvailable(), isTrue);
    expect(upgrader.shouldDisplayUpgrade(), isTrue);
    expect(upgrader.blocked(), isTrue);
    expect(upgrader.versionInfo?.isCriticalUpdate, isTrue);
  });

  test('fetch failure fails open (no alert)', () async {
    final upgrader = await readyUpgrader(fixtureXml: '', statusCode: 500);
    expect(upgrader.isUpdateAvailable(), isFalse);
    expect(upgrader.shouldDisplayUpgrade(), isFalse);
    expect(upgrader.blocked(), isFalse);
  });

  testWidgets('optional alert shows Ignore and Later', (tester) async {
    final xml = _readFixture('optional.xml');
    final requestedUrls = <String>[];
    final upgrader = createAppUpgrader(
      env: env,
      client: recordingClient(xml, requestedUrls),
      upgraderOS: MockUpgraderOS(android: true),
      messages: UpgraderMessages(code: 'es'),
    )..installPackageInfo(packageInfo: packageInfo());

    await tester.runAsync(() async {
      await upgrader.initialize();
    });
    await tester.pumpAndSettle();

    expect(upgrader.isUpdateAvailable(), isTrue);
    expect(upgrader.blocked(), isFalse);
    expect(requestedUrls, isNot(anyElement(contains('play.google.com'))));

    await tester.pumpWidget(
      _harness(upgrader: upgrader, locale: const Locale('es')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('upgrader_alert_dialog')), findsOneWidget);
    expect(find.text(upgrader.state.messages!.buttonTitleIgnore), findsOneWidget);
    expect(find.text(upgrader.state.messages!.buttonTitleLater), findsOneWidget);
    expect(find.text(upgrader.state.messages!.buttonTitleUpdate), findsOneWidget);
    expect(find.text(upgrader.state.messages!.prompt), findsOneWidget);
  });

  testWidgets('critical alert hides Ignore, Later, and prompt; back does not pop', (
    tester,
  ) async {
    final xml = _readFixture('critical.xml');
    final requestedUrls = <String>[];
    final upgrader = createAppUpgrader(
      env: env,
      client: recordingClient(xml, requestedUrls),
      upgraderOS: MockUpgraderOS(android: true),
      messages: UpgraderMessages(code: 'es'),
    )..installPackageInfo(packageInfo: packageInfo());

    await tester.runAsync(() async {
      await upgrader.initialize();
    });
    await tester.pumpAndSettle();

    expect(upgrader.blocked(), isTrue);
    expect(requestedUrls, isNot(anyElement(contains('play.google.com'))));

    await tester.pumpWidget(
      _harness(upgrader: upgrader, locale: const Locale('es')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('upgrader_alert_dialog')), findsOneWidget);
    expect(find.text(upgrader.state.messages!.buttonTitleIgnore), findsNothing);
    expect(find.text(upgrader.state.messages!.buttonTitleLater), findsNothing);
    expect(find.text(upgrader.state.messages!.buttonTitleUpdate), findsOneWidget);
    expect(find.text(upgrader.state.messages!.prompt), findsNothing);

    final state = tester.state<UpgradeAlertState>(find.byType(AppUpgradeAlert));
    expect(state.onCanPop(), isFalse);
  });

  testWidgets('AppUpgraderMessages use gen-l10n Spanish copy', (tester) async {
    late AppUpgraderMessages messages;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            messages = AppUpgraderMessages.fromContext(context)!;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(messages.title, 'Actualiza Paga Aquí');
    expect(messages.buttonTitleUpdate, 'Actualizar');
    expect(messages.buttonTitleIgnore, 'Ignorar');
    expect(messages.body, contains('{{appName}}'));
  });
}

Widget _harness({
  required Upgrader upgrader,
  Locale locale = const Locale('es'),
}) {
  return MaterialApp(
    locale: locale,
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
    home: AppUpgradeAlert(
      upgrader: upgrader,
      barrierDismissible: false,
      shouldPopScope: () => false,
      child: const Scaffold(body: Text('home')),
    ),
  );
}

String _readFixture(String name) {
  return File('test/fixtures/appcast/$name').readAsStringSync();
}

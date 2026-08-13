import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/l10n/app_locale.dart';
import 'package:paga_aqui/core/l10n/locale_cubit.dart';
import 'package:paga_aqui/data/providers/locale/locale_local_cache.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(LocaleCubit cubit) {
  return BlocProvider.value(
    value: cubit,
    child: BlocBuilder<LocaleCubit, LocaleState>(
      builder: (context, state) {
        return MaterialApp(
          locale: state.overrideLocale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeListResolutionCallback: resolveAppLocale,
          localeResolutionCallback: (locale, supportedLocales) =>
              resolveAppLocale(
                locale != null ? [locale] : null,
                supportedLocales,
              ),
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Text(context.l10n.profileChangeLanguage),
          ),
        );
      },
    ),
  );
}

Future<LocaleLocalCache> _cache([String? languageCode]) async {
  SharedPreferences.setMockInitialValues({
    if (languageCode != null) LocaleLocalCache.storageKey: languageCode,
  });
  return LocaleLocalCache(prefs: await SharedPreferences.getInstance());
}

void main() {
  Future<AppLocalizations> l10n(Locale locale) {
    return AppLocalizations.delegate.load(locale);
  }

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocalesTestValue();
  });

  testWidgets('saved English overrides a Spanish device locale', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('es')];
    final cubit = LocaleCubit(await _cache('en'));
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(cubit));

    expect(
      find.text((await l10n(const Locale('en'))).profileChangeLanguage),
      findsOneWidget,
    );
    expect(
      find.text((await l10n(const Locale('es'))).profileChangeLanguage),
      findsNothing,
    );
  });

  testWidgets('saved Spanish overrides an English device locale', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('en')];
    final cubit = LocaleCubit(await _cache('es'));
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(cubit));

    expect(
      find.text((await l10n(const Locale('es'))).profileChangeLanguage),
      findsOneWidget,
    );
    expect(
      find.text((await l10n(const Locale('en'))).profileChangeLanguage),
      findsNothing,
    );
  });

  testWidgets('no preference follows a Spanish device locale', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('es')];
    final cubit = LocaleCubit(await _cache());
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(cubit));

    expect(
      find.text((await l10n(const Locale('es'))).profileChangeLanguage),
      findsOneWidget,
    );
    expect(
      find.text((await l10n(const Locale('en'))).profileChangeLanguage),
      findsNothing,
    );
  });

  testWidgets('no preference defaults to Spanish for an unsupported device', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('fr')];
    final cubit = LocaleCubit(await _cache());
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(cubit));

    expect(
      find.text((await l10n(const Locale('es'))).profileChangeLanguage),
      findsOneWidget,
    );
    expect(
      find.text((await l10n(const Locale('en'))).profileChangeLanguage),
      findsNothing,
    );
  });
}

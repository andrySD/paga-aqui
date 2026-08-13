import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/core/theme/theme_cubit.dart';
import 'package:paga_aqui/data/providers/theme/theme_local_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(ThemeCubit cubit) {
  return BlocProvider.value(
    value: cubit,
    child: BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return MaterialApp(
          theme: ThemeData(
            brightness: Brightness.light,
            extensions: const [AppColorScheme.light],
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            extensions: const [AppColorScheme.dark],
          ),
          themeMode: state.overrideMode ?? ThemeMode.system,
          home: Builder(
            builder: (context) {
              final brightness = Theme.of(context).brightness;
              return Text(
                brightness == Brightness.dark ? 'dark' : 'light',
                key: const Key('themeBrightness'),
              );
            },
          ),
        );
      },
    ),
  );
}

Future<ThemeLocalCache> _cache([String? mode]) async {
  SharedPreferences.setMockInitialValues({
    ThemeLocalCache.storageKey: ?mode,
  });
  return ThemeLocalCache(prefs: await SharedPreferences.getInstance());
}

void main() {
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearPlatformBrightnessTestValue();
  });

  testWidgets('saved light overrides a dark platform brightness', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    final cubit = ThemeCubit(await _cache('light'));
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(cubit));

    expect(find.text('light'), findsOneWidget);
    expect(find.text('dark'), findsNothing);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });

  testWidgets('saved dark overrides a light platform brightness', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    final cubit = ThemeCubit(await _cache('dark'));
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(cubit));

    expect(find.text('dark'), findsOneWidget);
    expect(find.text('light'), findsNothing);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('no preference follows a dark platform brightness', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    final cubit = ThemeCubit(await _cache());
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(cubit));

    expect(find.text('dark'), findsOneWidget);
    expect(find.text('light'), findsNothing);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
  });

  testWidgets('no preference follows a light platform brightness', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    final cubit = ThemeCubit(await _cache());
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(cubit));

    expect(find.text('light'), findsOneWidget);
    expect(find.text('dark'), findsNothing);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

Finder findAppSvg(SvgGenImage asset) {
  return find.byWidgetPredicate(
    (widget) => widget is AppSvgIcon && widget.asset.path == asset.path,
  );
}

Widget _wrap(Widget home) {
  return MaterialApp(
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
    home: home,
  );
}

void main() {
  testWidgets('error snackbar uses close svg not Material close', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => context.showSnackbar('fail', isError: true),
              child: const Text('err'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('err'));
    await tester.pumpAndSettle();

    expect(find.text('fail'), findsOneWidget);
    expect(findAppSvg(Assets.icons.close), findsOneWidget);
    expect(findAppSvg(Assets.icons.check), findsNothing);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  testWidgets('success snackbar uses check svg not Material check', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => context.showSnackbar('ok'),
              child: const Text('ok-btn'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ok-btn'));
    await tester.pumpAndSettle();

    expect(find.text('ok'), findsOneWidget);
    expect(findAppSvg(Assets.icons.check), findsOneWidget);
    expect(findAppSvg(Assets.icons.close), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
  });

  testWidgets('error snackbar replaces a visible success icon', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () => context.showSnackbar('ok'),
                  child: const Text('ok-btn'),
                ),
                TextButton(
                  onPressed: () => context.showSnackbar('fail', isError: true),
                  child: const Text('err'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ok-btn'));
    await tester.pumpAndSettle();
    expect(findAppSvg(Assets.icons.check), findsOneWidget);

    await tester.tap(find.text('err'));
    await tester.pumpAndSettle();

    expect(find.text('fail'), findsOneWidget);
    expect(find.text('ok'), findsNothing);
    expect(findAppSvg(Assets.icons.close), findsOneWidget);
    expect(findAppSvg(Assets.icons.check), findsNothing);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/app/shell/floating_nav_bar.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

Finder findAppSvg(SvgGenImage asset) {
  return find.byWidgetPredicate(
    (widget) => widget is AppSvgIcon && widget.asset.path == asset.path,
  );
}

Widget _wrap(Widget child) {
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
    home: Scaffold(body: const SizedBox.shrink(), bottomNavigationBar: child),
  );
}

void main() {
  testWidgets('map tab selected uses filled map and outline siblings', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(FloatingNavBar(selectedIndex: 0, onDestinationSelected: (_) {})),
    );
    await tester.pump();

    expect(findAppSvg(Assets.icons.navMapFilled), findsOneWidget);
    expect(findAppSvg(Assets.icons.navFavorite), findsOneWidget);
    expect(findAppSvg(Assets.icons.profilePerson), findsOneWidget);
    expect(findAppSvg(Assets.icons.navMap), findsNothing);
    expect(findAppSvg(Assets.icons.navFavoriteFilled), findsNothing);
    expect(findAppSvg(Assets.icons.navPersonFilled), findsNothing);
    expect(find.byIcon(Icons.map), findsNothing);
    expect(find.byIcon(Icons.map_outlined), findsNothing);
    expect(find.byIcon(Icons.favorite), findsNothing);
    expect(find.byIcon(Icons.person), findsNothing);
  });

  testWidgets('selecting favorites fills heart and unfills map', (
    tester,
  ) async {
    var index = 0;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) {
            return FloatingNavBar(
              selectedIndex: index,
              onDestinationSelected: (next) => setState(() => index = next),
            );
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(findAppSvg(Assets.icons.navFavoriteFilled), findsOneWidget);
    expect(findAppSvg(Assets.icons.navMap), findsOneWidget);
    expect(findAppSvg(Assets.icons.profilePerson), findsOneWidget);
    expect(findAppSvg(Assets.icons.navMapFilled), findsNothing);
    expect(findAppSvg(Assets.icons.navFavorite), findsNothing);
    expect(findAppSvg(Assets.icons.navPersonFilled), findsNothing);
    expect(find.byIcon(Icons.favorite), findsNothing);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
  });

  testWidgets('re-tapping selected tab does not fill other destinations', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        FloatingNavBar(selectedIndex: 0, onDestinationSelected: (_) => taps++),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Map'));
    await tester.pump();

    expect(taps, 1);
    expect(findAppSvg(Assets.icons.navMapFilled), findsOneWidget);
    expect(findAppSvg(Assets.icons.navFavoriteFilled), findsNothing);
    expect(findAppSvg(Assets.icons.navPersonFilled), findsNothing);
  });
}

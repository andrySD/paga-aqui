import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/data/models/place/place_type.dart';
import 'package:paga_aqui/features/map/components/place_form_types/bloc/place_form_types_cubit.dart';
import 'package:paga_aqui/features/map/presentation/place_type_picker_sheet.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

ValueKey<String> _chip(String wire) => ValueKey('place-type-$wire');

Widget _app(PlaceFormTypesCubit cubit) {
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
      useMaterial3: true,
      extensions: const [AppColorScheme.light],
    ),
    home: BlocProvider.value(
      value: cubit,
      child: const Scaffold(body: PlaceTypePickerSheet()),
    ),
  );
}

void main() {
  testWidgets('toggling a chip does not change its size', (tester) async {
    final cubit = PlaceFormTypesCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(_app(cubit));

    final cafe = find.byKey(_chip('cafe'));
    final before = tester.getSize(cafe);
    await tester.tap(cafe);
    await tester.pump();
    final after = tester.getSize(cafe);

    expect(cubit.state.types, [PlaceType.cafe]);
    expect(after.width, before.width);
    expect(after.height, before.height);
  });

  testWidgets('catalog lists food shopping and lodging without hiding groups', (
    tester,
  ) async {
    final cubit = PlaceFormTypesCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(_app(cubit));

    expect(find.text('🍽️ Food'), findsOneWidget);
    expect(find.byKey(_chip('cafe')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(_chip('market')),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('🛒 Shopping'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(_chip('lodging')),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('🛠️ Services'), findsOneWidget);
    expect(find.byKey(_chip('lodging')), findsOneWidget);
  });

  testWidgets('tapping a selected type again clears it', (tester) async {
    final cubit = PlaceFormTypesCubit(initial: const [PlaceType.cafe]);
    addTearDown(cubit.close);
    await tester.pumpWidget(_app(cubit));

    await tester.tap(find.byKey(_chip('cafe')));
    await tester.pump();
    expect(cubit.state.types, isEmpty);
  });
}

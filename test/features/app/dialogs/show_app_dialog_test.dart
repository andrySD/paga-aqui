import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/app/dialogs/show_app_dialog.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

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

Finder _dialogBody() => find.text('Dialog body');

ScaleTransition _scale(WidgetTester tester) {
  return tester.widget<ScaleTransition>(
    find.byKey(AppDialogTransitions.scaleKey),
  );
}

Future<bool?> Function() _openButton(
  BuildContext context, {
  bool barrierDismissible = true,
}) {
  return () {
    return showAppDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) {
        return AlertDialog(
          content: const Text('Dialog body'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );
  };
}

void main() {
  testWidgets('enter settles at full scale with fade and dialog content', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: _openButton(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(_dialogBody(), findsOneWidget);
    expect(find.byType(FadeTransition), findsWidgets);
    expect(_scale(tester).scale.value, 1);
  });

  testWidgets('enter starts at scaleBegin before the motion finishes', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: _openButton(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pump();

    expect(_dialogBody(), findsOneWidget);
    expect(
      _scale(tester).scale.value,
      closeTo(AppDialogTransitions.scaleBegin, 0.001),
    );
  });

  testWidgets('confirm returns true and cancel returns false', (tester) async {
    late Future<bool?> pending;
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) {
              final open = _openButton(context);
              return TextButton(
                onPressed: () => pending = open(),
                child: const Text('Open'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();

    expect(await pending, isTrue);
    expect(_dialogBody(), findsNothing);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(await pending, isFalse);
    expect(_dialogBody(), findsNothing);
  });

  testWidgets(
    'barrier tap pops when dismissible and must not change result to true',
    (tester) async {
      late Future<bool?> pending;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Builder(
              builder: (context) {
                final open = _openButton(context);
                return TextButton(
                  onPressed: () => pending = open(),
                  child: const Text('Open'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();

      expect(await pending, isNull);
      expect(_dialogBody(), findsNothing);
    },
  );

  testWidgets('barrier tap does not pop when dismissible is false', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: _openButton(context, barrierDismissible: false),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    expect(_dialogBody(), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('barrier tap during enter still dismisses', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: _openButton(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pump();
    expect(_dialogBody(), findsOneWidget);

    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    expect(_dialogBody(), findsNothing);
  });

  testWidgets('exit reverses scale then removes the dialog', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: _openButton(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(_scale(tester).scale.value, 1);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(_dialogBody(), findsOneWidget);
    expect(_scale(tester).scale.value, lessThan(1));

    await tester.pumpAndSettle();
    expect(_dialogBody(), findsNothing);
  });

  testWidgets('barrier uses modalBarrier color', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: _openButton(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ModalBarrier &&
            widget.color == AppColorScheme.light.modalBarrier,
      ),
      findsOneWidget,
    );
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/features/contact/presentation/contact_message_sheet.dart';
import 'package:paga_aqui/features/contact/presentation/contact_write_button.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

class _FakeRepository implements ContactMessageRepository {
  Object? error;
  Completer<void>? delay;
  final calls =
      <
        ({
          String message,
          String phone,
          String email,
          ContactMessageSource source,
        })
      >[];

  @override
  Future<void> submit({
    required String message,
    required String phone,
    required String email,
    required ContactMessageSource source,
  }) async {
    calls.add((message: message, phone: phone, email: email, source: source));
    if (delay != null) await delay!.future;
    if (error case final error?) throw error;
  }
}

Widget _wrap(Widget home, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(extensions: const [AppColorScheme.light]),
    home: Scaffold(body: home),
  );
}

Future<AppLocalizations> _l10n([Locale locale = const Locale('en')]) {
  return AppLocalizations.delegate.load(locale);
}

void main() {
  testWidgets('submit stays disabled until there is a message', (tester) async {
    final l10n = await _l10n();
    final repository = _FakeRepository();
    await tester.pumpWidget(
      _wrap(
        ContactWriteButton(
          source: ContactMessageSource.license,
          repository: repository,
        ),
      ),
    );
    final writeButton = tester.widget<OutlinedButton>(
      find.byKey(const Key('contact-write-license')),
    );
    expect(
      writeButton.style?.side?.resolve(const <WidgetState>{}),
      BorderSide(color: AppColorScheme.light.inputFocusedBorder),
    );
    expect(find.byKey(const Key('contact-write-trailing-icon')), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
    final labelRight = tester
        .getBottomRight(
          find.descendant(
            of: find.byKey(const Key('contact-write-license')),
            matching: find.text(l10n.contactMessageWriteToUs),
          ),
        )
        .dx;
    final iconLeft = tester
        .getTopLeft(find.byKey(const Key('contact-write-trailing-icon')))
        .dx;
    expect(iconLeft, greaterThan(labelRight));
    expect(iconLeft - labelRight, greaterThanOrEqualTo(6));

    await tester.tap(find.byKey(const Key('contact-write-license')));
    await tester.pumpAndSettle();

    FilledButton submitButton() => tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('contact-message-submit')),
        matching: find.byType(FilledButton),
      ),
    );

    expect(submitButton().onPressed, isNull);
    expect(
      find.descendant(
        of: find.byType(ContactMessageSheet),
        matching: find.text(l10n.contactMessageSheetTitle),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(ContactMessageSheet),
        matching: find.text(l10n.contactMessageFollowUpHint),
      ),
      findsNothing,
    );
    expect(find.byKey(const Key('contact-message-field')), findsOneWidget);
    expect(find.text(l10n.contactMessagePhoneLabel), findsOneWidget);
    expect(find.text(l10n.contactMessageEmailLabel), findsOneWidget);
    expect(find.textContaining('(Optional)'), findsNWidgets(2));

    await tester.enterText(
      find.byKey(const Key('contact-message-field')),
      'Need help',
    );
    await tester.pump();
    expect(submitButton().onPressed, isNotNull);
    expect(find.text(l10n.contactMessageHint), findsOneWidget);
    expect(l10n.contactMessagePhoneHint, '00000000');
    expect(find.text(l10n.contactMessagePhoneHint), findsOneWidget);
    expect(find.text(l10n.contactMessageEmailHint), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('write-to-us stretches to the parent width', (tester) async {
    const parentWidth = 280.0;
    final l10n = await _l10n();
    await tester.pumpWidget(
      _wrap(
        Center(
          child: SizedBox(
            width: parentWidth,
            child: const ContactWriteButton(source: ContactMessageSource.trial),
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(const Key('contact-write-trial'))).width,
      parentWidth,
    );
    final labelRight = tester
        .getBottomRight(find.text(l10n.contactMessageWriteToUs))
        .dx;
    final iconLeft = tester
        .getTopLeft(find.byKey(const Key('contact-write-trailing-icon')))
        .dx;
    final buttonRight = tester
        .getBottomRight(find.byKey(const Key('contact-write-trial')))
        .dx;
    expect(iconLeft - labelRight, inInclusiveRange(6, 12));
    expect(buttonRight - iconLeft, greaterThan(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('write-to-us does not overflow in a narrow parent', (
    tester,
  ) async {
    const parentWidth = 180.0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(extensions: const [AppColorScheme.light]),
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.8)),
            child: child!,
          );
        },
        home: const Scaffold(
          body: SizedBox(
            width: parentWidth,
            child: ContactWriteButton(source: ContactMessageSource.license),
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(const Key('contact-write-license'))).width,
      parentWidth,
    );
    expect(find.byKey(const Key('contact-write-trailing-icon')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('message field keeps a fixed size while text scrolls', (
    tester,
  ) async {
    final repository = _FakeRepository();
    await tester.pumpWidget(
      _wrap(
        ContactWriteButton(
          source: ContactMessageSource.license,
          repository: repository,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('contact-write-license')));
    await tester.pumpAndSettle();

    final field = find.byKey(const Key('contact-message-field'));
    final before = tester.getSize(field);

    await tester.enterText(
      field,
      List.filled(12, 'A long line that should wrap and scroll').join('\n'),
    );
    await tester.pump();

    final after = tester.getSize(field);
    expect(after.height, before.height);
    expect(after.width, before.width);
    expect(
      find.descendant(
        of: find.byType(Scrollbar),
        matching: find.byKey(const Key('contact-message-field')),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('contact-message-submit')), findsOneWidget);
  });

  testWidgets('submit stays fully on screen on a short profile-sized view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeRepository();
    await tester.pumpWidget(
      _wrap(
        ContactWriteButton(
          source: ContactMessageSource.profile,
          repository: repository,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('contact-write-profile')));
    await tester.pumpAndSettle();

    final submit = tester.getRect(
      find.byKey(const Key('contact-message-submit')),
    );
    expect(submit.top, greaterThanOrEqualTo(0));
    expect(submit.bottom, lessThanOrEqualTo(844));
    expect(submit.height, greaterThan(40));
  });

  testWidgets('success dismisses the sheet and shows a snackbar', (
    tester,
  ) async {
    final l10n = await _l10n();
    final repository = _FakeRepository();
    await tester.pumpWidget(
      _wrap(
        ContactWriteButton(
          source: ContactMessageSource.trial,
          repository: repository,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('contact-write-trial')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('contact-message-field')),
      'A suggestion',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('contact-message-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contact-message-field')), findsNothing);
    expect(find.text(l10n.contactMessageSuccess), findsOneWidget);
    expect(repository.calls.single.source, ContactMessageSource.trial);
  });

  testWidgets('Spanish success snackbar thanks the writer', (tester) async {
    const locale = Locale('es');
    final l10n = await _l10n(locale);
    final repository = _FakeRepository();
    await tester.pumpWidget(
      _wrap(
        ContactWriteButton(
          source: ContactMessageSource.license,
          repository: repository,
        ),
        locale: locale,
      ),
    );
    await tester.tap(find.byKey(const Key('contact-write-license')));
    await tester.pumpAndSettle();

    expect(find.text('00000000'), findsOneWidget);
    expect(find.text('correo@ejemplo.com'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('contact-message-field')),
      'Una sugerencia',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('contact-message-submit')));
    await tester.pumpAndSettle();

    expect(l10n.contactMessageSuccess, 'Mensaje enviado. Gracias por escribirnos.');
    expect(find.text(l10n.contactMessageSuccess), findsOneWidget);
    expect(find.textContaining('si dejaste'), findsNothing);
  });

  testWidgets('invalid email and short phone stay on the sheet', (tester) async {
    final l10n = await _l10n();
    final repository = _FakeRepository();
    await tester.pumpWidget(
      _wrap(
        ContactWriteButton(
          source: ContactMessageSource.license,
          repository: repository,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('contact-write-license')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('contact-message-field')), 'g');
    await tester.enterText(
      find.byKey(const Key('contact-message-phone')),
      '666666',
    );
    await tester.enterText(find.byKey(const Key('contact-message-email')), 'cc');
    await tester.pump();
    await tester.tap(find.byKey(const Key('contact-message-submit')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.contactMessageEmailInvalid), findsOneWidget);
    expect(find.text(l10n.contactMessagePhoneInvalid), findsOneWidget);
    expect(find.byKey(const Key('contact-message-field')), findsOneWidget);
    expect(find.text(l10n.contactMessageSuccess), findsNothing);
    expect(repository.calls, isEmpty);
  });

  testWidgets('phone field strips pasted letters', (tester) async {
    final repository = _FakeRepository();
    await tester.pumpWidget(
      _wrap(
        ContactWriteButton(
          source: ContactMessageSource.license,
          repository: repository,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('contact-write-license')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('contact-message-phone')),
      'ab+53c5111-1111xyz',
    );
    await tester.pump();

    final editable = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('contact-message-phone')),
        matching: find.byType(EditableText),
      ),
    );
    expect(editable.controller.text, '+5351111111');
  });

  testWidgets('failure keeps the draft and shows a localized error', (
    tester,
  ) async {
    final l10n = await _l10n();
    final repository = _FakeRepository()..error = AppError.networkFailed;
    await tester.pumpWidget(
      _wrap(
        ContactWriteButton(
          source: ContactMessageSource.profile,
          repository: repository,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('contact-write-profile')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('contact-message-field')),
      'Need help',
    );
    await tester.enterText(
      find.byKey(const Key('contact-message-phone')),
      '+5351111111',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('contact-message-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contact-message-field')), findsOneWidget);
    expect(find.byKey(const Key('contact-message-error')), findsOneWidget);
    expect(find.text('Need help'), findsOneWidget);
    expect(find.text('+5351111111'), findsOneWidget);
    expect(find.text(l10n.errorNetworkFailed), findsOneWidget);
    expect(find.text(l10n.contactMessageSuccess), findsNothing);
  });

  testWidgets('double tap does not submit twice while in flight', (
    tester,
  ) async {
    final delay = Completer<void>();
    final repository = _FakeRepository()..delay = delay;
    await tester.pumpWidget(
      _wrap(
        ContactWriteButton(
          source: ContactMessageSource.license,
          repository: repository,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('contact-write-license')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('contact-message-field')),
      'Need help',
    );
    await tester.enterText(
      find.byKey(const Key('contact-message-email')),
      'user@example.com',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('contact-message-submit')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('contact-message-submit')));
    await tester.pump();

    expect(repository.calls, hasLength(1));
    delay.complete();
    await tester.pumpAndSettle();
  });
}

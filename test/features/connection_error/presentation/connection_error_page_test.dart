import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/connection_error/presentation/connection_error_page.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

Widget _testApp(Locale locale, {RetryErrorPageConfig? config}) {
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
    home: ConnectionErrorPage(config: config),
  );
}

void main() {
  testWidgets('renders spanish connection error copy and animation', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const Locale('es')));
    await tester.pump();

    expect(find.byKey(const Key('connection-error-animation')), findsOneWidget);
    expect(
      tester
          .widget<LottieBuilder>(
            find.byKey(const Key('connection-error-animation')),
          )
          .repeat,
      isTrue,
    );
    expect(find.text('Sin conexión'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('renders english connection error copy', (tester) async {
    await tester.pumpWidget(_testApp(const Locale('en')));
    await tester.pump();

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('does not show maintenance copy', (tester) async {
    await tester.pumpWidget(_testApp(const Locale('es')));
    await tester.pump();

    expect(find.text('Estamos en mantenimiento'), findsNothing);
    expect(find.byKey(const Key('maintenance-animation')), findsNothing);
  });

  testWidgets('renders custom access-verification config and retries', (
    tester,
  ) async {
    var retryCalls = 0;
    await tester.pumpWidget(
      _testApp(
        const Locale('es'),
        config: RetryErrorPageConfig(
          animation: Assets.noAccess,
          animationKey: const Key('access-verification-error-animation'),
          animationSemantics: 'Acceso no verificado',
          title: 'No pudimos verificar tu acceso',
          subtitle: 'Confirma este dispositivo para continuar.',
          repeat: false,
          onRetry: () async {
            retryCalls++;
          },
        ),
      ),
    );
    await tester.pump();

    expect(
      find.byKey(const Key('access-verification-error-animation')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<LottieBuilder>(
            find.byKey(const Key('access-verification-error-animation')),
          )
          .repeat,
      isFalse,
    );
    expect(find.byKey(const Key('connection-error-animation')), findsNothing);
    expect(find.text('No pudimos verificar tu acceso'), findsOneWidget);
    expect(
      find.text('Confirma este dispositivo para continuar.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Reintentar'));
    await tester.pump();
    expect(retryCalls, 1);
    expect(
      tester
          .widget<PrimaryButton>(
            find.byKey(const Key('connection-error-retry')),
          )
          .isLoading,
      isFalse,
    );
  });

  testWidgets('retry loading stays on the button until onRetry finishes', (
    tester,
  ) async {
    final retry = Completer<void>();
    var retryCalls = 0;
    await tester.pumpWidget(
      _testApp(
        const Locale('es'),
        config: RetryErrorPageConfig(
          animation: Assets.noAccess,
          animationKey: const Key('access-verification-error-animation'),
          animationSemantics: 'Acceso no verificado',
          title: 'No pudimos verificar tu acceso',
          repeat: false,
          onRetry: () async {
            retryCalls++;
            await retry.future;
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('connection-error-retry')));
    await tester.pump();

    expect(retryCalls, 1);
    expect(
      tester
          .widget<PrimaryButton>(
            find.byKey(const Key('connection-error-retry')),
          )
          .isLoading,
      isTrue,
    );

    await tester.tap(find.byKey(const Key('connection-error-retry')));
    await tester.pump();
    expect(retryCalls, 1);

    retry.complete();
    await tester.pump();
    expect(
      tester
          .widget<PrimaryButton>(
            find.byKey(const Key('connection-error-retry')),
          )
          .isLoading,
      isFalse,
    );
  });

  testWidgets('retry loading clears when onRetry throws', (tester) async {
    await tester.pumpWidget(
      _testApp(
        const Locale('es'),
        config: RetryErrorPageConfig(
          animation: Assets.noInternet,
          animationKey: const Key('connection-error-animation'),
          animationSemantics: 'Sin conexión',
          title: 'Sin conexión',
          onRetry: () async {
            throw StateError('retry failed');
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('connection-error-retry')));
    await tester.pump();

    expect(
      tester
          .widget<PrimaryButton>(
            find.byKey(const Key('connection-error-retry')),
          )
          .isLoading,
      isFalse,
    );
  });
}

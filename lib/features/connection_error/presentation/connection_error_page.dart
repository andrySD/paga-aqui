import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/startup/maintenance_gate_notifier.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/connection_error/bloc/connection_error_retry_cubit.dart';
import 'package:paga_aqui/features/onboarding/presentation/dotlottie_decoder.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';

enum ConnectionErrorVariant {
  connection,
  accessVerification;

  static ConnectionErrorVariant fromQuery(String? value) {
    if (value == ConnectionErrorVariant.accessVerification.name) {
      return ConnectionErrorVariant.accessVerification;
    }
    return ConnectionErrorVariant.connection;
  }
}

final class RetryErrorPageConfig {
  const RetryErrorPageConfig({
    required this.animation,
    required this.animationKey,
    required this.animationSemantics,
    required this.title,
    required this.onRetry,
    this.subtitle,
    this.repeat = true,
  });

  final LottieGenImage animation;
  final Key animationKey;
  final String animationSemantics;
  final String title;
  final String? subtitle;
  final bool repeat;
  final Future<void> Function() onRetry;
}

class ConnectionErrorPage extends StatelessWidget {
  const ConnectionErrorPage({this.config, super.key});

  final RetryErrorPageConfig? config;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final resolved =
        config ??
        RetryErrorPageConfig(
          animation: Assets.noInternet,
          animationKey: const Key('connection-error-animation'),
          animationSemantics: l10n.connectionErrorAnimationSemantics,
          title: l10n.connectionErrorTitle,
          onRetry: () =>
              di<MaintenanceGateNotifier>().refresh(enterPending: false),
        );

    return BlocProvider(
      create: (_) => ConnectionErrorRetryCubit(),
      child: PopScope(
        canPop: false,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Semantics(
                      label: resolved.animationSemantics,
                      image: true,
                      child: SizedBox(
                        height: 220,
                        child: resolved.animation.lottie(
                          key: resolved.animationKey,
                          decoder: decodeDotLottie,
                          repeat: resolved.repeat,
                          fit: BoxFit.contain,
                          frameBuilder: (context, child, composition) {
                            if (composition != null) return child;
                            return const SizedBox.shrink();
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      resolved.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontFamily: FontFamily.fraunces,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (resolved.subtitle != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        resolved.subtitle!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: context.colorScheme.inputLabel,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    BlocBuilder<
                      ConnectionErrorRetryCubit,
                      ConnectionErrorRetryState
                    >(
                      builder: (context, retryState) {
                        return PrimaryButton(
                          key: const Key('connection-error-retry'),
                          label: l10n.retry,
                          icon: Assets.icons.refresh,
                          iconKey: const Key('connection-error-retry-icon'),
                          isLoading: retryState.isBusy,
                          onPressed: () => context
                              .read<ConnectionErrorRetryCubit>()
                              .retry(resolved.onRetry),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

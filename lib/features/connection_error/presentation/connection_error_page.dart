import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/startup/maintenance_gate_notifier.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/onboarding/presentation/dotlottie_decoder.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';

class ConnectionErrorPage extends StatelessWidget {
  const ConnectionErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return PopScope(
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
                    label: l10n.connectionErrorAnimationSemantics,
                    image: true,
                    child: SizedBox(
                      height: 220,
                      child: Assets.noInternet.lottie(
                        key: const Key('connection-error-animation'),
                        decoder: decodeDotLottie,
                        repeat: true,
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
                    l10n.connectionErrorTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontFamily: FontFamily.fraunces,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: l10n.retry,
                    icon: Assets.icons.refresh,
                    iconKey: const Key('connection-error-retry-icon'),
                    onPressed: () =>
                        di<MaintenanceGateNotifier>().refresh(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

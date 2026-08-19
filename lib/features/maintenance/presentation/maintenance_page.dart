import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/onboarding/presentation/dotlottie_decoder.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';

class MaintenancePage extends StatelessWidget {
  const MaintenancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colorScheme;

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
                    label: context.l10n.maintenanceAnimationSemantics,
                    image: true,
                    child: SizedBox(
                      height: 220,
                      child: Assets.maintance.lottie(
                        key: const Key('maintenance-animation'),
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
                    context.l10n.maintenanceTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontFamily: FontFamily.fraunces,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.maintenanceBody,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFamily: FontFamily.fraunces,
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                      color: colors.inputLabel,
                    ),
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

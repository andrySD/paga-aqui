import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';

class MapTrialBar extends StatelessWidget {
  const MapTrialBar({required this.remainingDays, super.key, this.onBuy})
    : assert(remainingDays >= 1 && remainingDays <= 3);

  final int remainingDays;
  final VoidCallback? onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final daysLabel = l10n.trialDaysRemaining(remainingDays);

    return Semantics(
      key: const Key('map-trial-bar'),
      container: true,
      label: '${l10n.trialModeLabel}. $daysLabel',
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.trialBannerStart, colors.trialBannerEnd],
          ),
          boxShadow: [
            BoxShadow(
              color: colors.navBarShadow,
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stackAction =
                  constraints.maxWidth < 340 ||
                  MediaQuery.textScalerOf(context).scale(1) >= 1.5;
              final info = _TrialInfo(
                modeLabel: l10n.trialModeLabel,
                daysLabel: daysLabel,
              );
              final buyButton = _TrialBuyButton(
                onPressed:
                    onBuy ??
                    () => const LicenseRoute(manage: true).push(context),
              );

              if (stackAction) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: buyButton),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: info),
                  const SizedBox(width: 8),
                  buyButton,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TrialInfo extends StatelessWidget {
  const _TrialInfo({required this.modeLabel, required this.daysLabel});

  final String modeLabel;
  final String daysLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Row(
      children: [
        Icon(
          Icons.hourglass_bottom_rounded,
          color: colors.onTrialBanner,
          size: 26,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                modeLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.onTrialBanner,
                  fontFamily: FontFamily.fraunces,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                daysLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onTrialBanner.withValues(alpha: 0.88),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrialBuyButton extends StatelessWidget {
  const _TrialBuyButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return TextButton(
      key: const Key('map-trial-buy-button'),
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: colors.onTrialBannerButton,
        backgroundColor: colors.trialBannerButton,
        minimumSize: const Size(76, 40),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      child: Text(context.l10n.trialBuy),
    );
  }
}

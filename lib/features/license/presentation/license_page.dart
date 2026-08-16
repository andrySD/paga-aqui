import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/onboarding/presentation/dotlottie_decoder.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';

/// Paywall after onboarding: verify or purchase an Apklis license.
class LicenseGatePage extends StatelessWidget {
  const LicenseGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colorScheme;

    return BlocListener<LicenseBloc, LicenseState>(
      listenWhen: (previous, current) =>
          !previous.isUnlocked && current.isUnlocked,
      listener: (context, state) => const MapRoute().go(context),
      child: PopScope(
        canPop: false,
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: BlocBuilder<LicenseBloc, LicenseState>(
                builder: (context, state) {
                  final titleStyle = theme.textTheme.headlineMedium?.copyWith(
                    fontFamily: FontFamily.fraunces,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                    letterSpacing: -0.5,
                  );
                  final bodyStyle = theme.textTheme.titleMedium?.copyWith(
                    fontFamily: FontFamily.fraunces,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                    color: colors.inputLabel,
                  );
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _LicenseAnimation(),
                        const SizedBox(height: 12),
                        Text(
                          l10n.licenseVerificationTitle,
                          textAlign: TextAlign.center,
                          style: titleStyle,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.licenseVerificationSubtitle,
                          textAlign: TextAlign.center,
                          style: bodyStyle,
                        ),
                        if (state.isChecking) ...[
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(l10n.licenseChecking, style: bodyStyle),
                            ],
                          ),
                        ],
                        if (state.errorCode != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            context.localizeError(code: state.errorCode!),
                            textAlign: TextAlign.center,
                            style: bodyStyle?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        PrimaryButton(
                          label: l10n.licensePurchase,
                          icon: Assets.icons.licensePurchase,
                          iconKey: const Key('license-purchase-icon'),
                          isLoading: state.isPurchasing,
                          isDisabled: state.isBusy,
                          onPressed: () => context.read<LicenseBloc>().add(
                            const LicenseEvent.purchasePressed(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          label: l10n.licenseRetry,
                          icon: Assets.icons.licenseVerify,
                          iconKey: const Key('license-verify-icon'),
                          isDisabled: state.isBusy,
                          infiniteWidth: true,
                          onPressed: () => context.read<LicenseBloc>().add(
                            const LicenseEvent.retryPressed(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextButton.icon(
                          onPressed: state.isBusy
                              ? null
                              : () => context.read<LicenseBloc>().add(
                                  const LicenseEvent.openApklisPressed(),
                                ),
                          icon: AppSvgIcon(
                            key: const Key('license-open-apklis-icon'),
                            asset: Assets.icons.openExternal,
                            color: state.isBusy
                                ? Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.38)
                                : Theme.of(context).colorScheme.primary,
                            size: 18,
                          ),
                          label: Text(l10n.licenseOpenApklis),
                        ),
                        TextButton.icon(
                          key: const Key('license-tips-help'),
                          onPressed: () =>
                              _LicenseTipsBottomSheet.show(context),
                          icon: const Icon(
                            Icons.help_outline_rounded,
                            size: 18,
                          ),
                          label: Text(
                            l10n.licenseTipsHelpLink,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LicenseAnimation extends StatelessWidget {
  const _LicenseAnimation();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.licenseHeroSemantics,
      image: true,
      child: SizedBox(
        height: 190,
        child: Assets.license.lottie(
          key: const Key('license-animation'),
          decoder: decodeDotLottie,
          repeat: true,
          fit: BoxFit.contain,
          frameBuilder: (context, child, composition) {
            if (composition != null) return child;
            return const SizedBox.shrink();
          },
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _LicenseTipsBottomSheet extends StatelessWidget {
  const _LicenseTipsBottomSheet();

  static Future<void> show(BuildContext context) {
    final colors = context.colorScheme;
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      barrierColor: colors.modalBarrier,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => const _LicenseTipsBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colorScheme;
    final tipStyle = theme.textTheme.bodyMedium?.copyWith(
      height: 1.35,
      color: colors.inputLabel,
    );
    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: colors.inputLabel,
      height: 1.35,
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.licenseTipsTitle, style: titleStyle),
            const SizedBox(height: 8),
            Text(l10n.licenseTipsWhy, style: tipStyle),
            const SizedBox(height: 12),
            _LicenseTipRow(
              text: l10n.licenseTipKeepApklisOpen,
              style: tipStyle,
            ),
            const SizedBox(height: 8),
            _LicenseTipRow(text: l10n.licenseTipRelogin, style: tipStyle),
            const SizedBox(height: 8),
            _LicenseTipRow(text: l10n.licenseTipWaitHour, style: tipStyle),
            const SizedBox(height: 20),
            PrimaryButton(
              label: l10n.licenseTipsGotIt,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LicenseTipRow extends StatelessWidget {
  const _LicenseTipRow({required this.text, required this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        ExcludeSemantics(
          child: Text(
            '•',
            style: style?.copyWith(
              color: colors.navBarSelected,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

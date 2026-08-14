import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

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
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: BlocBuilder<LicenseBloc, LicenseState>(
                builder: (context, state) {
                  final titleStyle = theme.textTheme.headlineSmall?.copyWith(
                    fontFamily: FontFamily.fraunces,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                    letterSpacing: -0.5,
                  );
                  final bodyStyle = theme.textTheme.titleMedium?.copyWith(
                    fontFamily: FontFamily.fraunces,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                    color: colors.inputHint,
                  );

                  if (state.isBusy) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l10n.licenseTitle, style: titleStyle),
                        const SizedBox(height: 24),
                        const Center(child: CircularProgressIndicator()),
                        const SizedBox(height: 24),
                        Text(
                          l10n.licenseChecking,
                          style: bodyStyle,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: SingleChildScrollView(
                            child: _LicenseTipsCard(
                              l10n: l10n,
                              bodyStyle: bodyStyle,
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final (title, body) = _copyForPaywall(l10n, state.paywallKind);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(l10n.licenseTitle, style: titleStyle),
                              const SizedBox(height: 12),
                              Text(
                                title,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontFamily: FontFamily.fraunces,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(body, style: bodyStyle),
                              if (state.remoteError != null &&
                                  state.remoteError!.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                Text(
                                  state.remoteError!,
                                  style: bodyStyle?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              _LicenseTipsCard(
                                l10n: l10n,
                                bodyStyle: bodyStyle,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: l10n.licensePurchase,
                        isLoading: state.isPurchasing,
                        isDisabled: state.isBusy,
                        onPressed: () => context.read<LicenseBloc>().add(
                          const LicenseEvent.purchasePressed(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: l10n.licenseRetry,
                        isDisabled: state.isBusy,
                        infiniteWidth: true,
                        onPressed: () => context.read<LicenseBloc>().add(
                          const LicenseEvent.retryPressed(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: state.isBusy
                            ? null
                            : () => context.read<LicenseBloc>().add(
                                const LicenseEvent.openApklisPressed(),
                              ),
                        child: Text(l10n.licenseOpenApklis),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  (String title, String body) _copyForPaywall(
    AppLocalizations l10n,
    LicensePaywallKind? kind,
  ) {
    return switch (kind) {
      LicensePaywallKind.unpaid => (l10n.licenseUnpaidTitle, l10n.licenseUnpaidBody),
      LicensePaywallKind.needsApklisAuth => (
        l10n.licenseNeedsAuthTitle,
        l10n.licenseNeedsAuthBody,
      ),
      LicensePaywallKind.unpublished => (
        l10n.licenseUnpublishedTitle,
        l10n.licenseUnpublishedBody,
      ),
      LicensePaywallKind.purchaseTimeout => (
        l10n.licensePluginErrorTitle,
        l10n.licensePurchaseTimeoutBody,
      ),
      LicensePaywallKind.pluginError || null => (
        l10n.licensePluginErrorTitle,
        l10n.licensePluginErrorBody,
      ),
    };
  }
}

class _LicenseTipsCard extends StatelessWidget {
  const _LicenseTipsCard({
    required this.l10n,
    required this.bodyStyle,
  });

  final AppLocalizations l10n;
  final TextStyle? bodyStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colorScheme;
    final tipStyle = theme.textTheme.bodyMedium?.copyWith(
      height: 1.35,
      color: colors.inputLabel,
    );
    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: colors.inputLabel,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.inputFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.inputBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.licenseTipsTitle, style: titleStyle),
            const SizedBox(height: 8),
            Text(l10n.licenseTipsWhy, style: bodyStyle),
            const SizedBox(height: 12),
            _LicenseTipRow(
              number: '1',
              text: l10n.licenseTipKeepApklisOpen,
              style: tipStyle,
            ),
            const SizedBox(height: 8),
            _LicenseTipRow(
              number: '2',
              text: l10n.licenseTipRelogin,
              style: tipStyle,
            ),
            const SizedBox(height: 8),
            _LicenseTipRow(
              number: '3',
              text: l10n.licenseTipWaitHour,
              style: tipStyle,
            ),
          ],
        ),
      ),
    );
  }
}

class _LicenseTipRow extends StatelessWidget {
  const _LicenseTipRow({
    required this.number,
    required this.text,
    required this.style,
  });

  final String number;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$number.',
          style: style?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.inputLabel,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/license/payment_guide_links.dart';
import 'package:paga_aqui/features/license/presentation/license_contact_row.dart';
import 'package:paga_aqui/features/onboarding/presentation/dotlottie_decoder.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';

/// Paywall after onboarding: verify or purchase an Apklis license.
class LicenseGatePage extends StatelessWidget {
  const LicenseGatePage({
    super.key,
    this.urlLauncher,
    this.contactMessageRepository,
    this.manageMode = false,
  });

  final AppUrlLauncher? urlLauncher;
  final ContactMessageRepository? contactMessageRepository;
  final bool manageMode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colorScheme;

    return BlocListener<LicenseBloc, LicenseState>(
      listenWhen: (previous, current) => !previous.isPaid && current.isPaid,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        final colors = context.colorScheme;
        final message = context.l10n.licensePurchaseSuccess;
        const MapRoute().go(context);
        messenger.showAppSnackbar(message, colors: colors);
      },
      child: PopScope(
        canPop: manageMode,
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
                    key: const Key('license-page-scroll'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (manageMode)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: BackButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                          ),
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
                              Flexible(
                                child: Text(
                                  l10n.licenseChecking,
                                  style: bodyStyle,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (state.errorCode != null && !state.isBusy) ...[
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
                        _LicenseHelpLink(
                          key: const Key('license-open-apklis'),
                          centerLabel: true,
                          icon: AppSvgIcon(
                            key: const Key('license-open-apklis-icon'),
                            asset: Assets.icons.openExternal,
                            color: state.isBusy
                                ? Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.38)
                                : Theme.of(context).colorScheme.primary,
                            size: 18,
                          ),
                          label: l10n.licenseOpenApklis,
                          onPressed: state.isBusy
                              ? null
                              : () => context.read<LicenseBloc>().add(
                                  const LicenseEvent.openApklisPressed(),
                                ),
                        ),
                        _LicenseHelpLink(
                          key: const Key('license-tips-help'),
                          icon: Icon(
                            Icons.help_outline_rounded,
                            size: 18,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          label: l10n.licenseTipsHelpLink,
                          onPressed: () => _LicenseTipsBottomSheet.show(
                            context,
                            urlLauncher: urlLauncher,
                          ),
                        ),
                        const SizedBox(height: 8),
                        LicenseContactRow(
                          urlLauncher: urlLauncher,
                          contactMessageRepository: contactMessageRepository,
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

class _LicenseHelpLink extends StatelessWidget {
  const _LicenseHelpLink({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.centerLabel = false,
    super.key,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final bool centerLabel;

  @override
  Widget build(BuildContext context) {
    final labelText = Text(
      label,
      textAlign: centerLabel ? TextAlign.center : TextAlign.start,
    );
    return TextButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: centerLabel
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          icon,
          const SizedBox(width: 8),
          if (centerLabel)
            Flexible(fit: FlexFit.loose, child: labelText)
          else
            Expanded(child: labelText),
        ],
      ),
    );
  }
}

class _LicenseAnimation extends StatelessWidget {
  const _LicenseAnimation();

  @override
  Widget build(BuildContext context) {
    final shortScreen = MediaQuery.sizeOf(context).height < 700;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return Semantics(
      label: context.l10n.licenseHeroSemantics,
      image: true,
      child: SizedBox(
        height: shortScreen ? 120 : 190,
        child: Assets.license.lottie(
          key: const Key('license-animation'),
          decoder: decodeDotLottie,
          repeat: !reduceMotion,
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
  const _LicenseTipsBottomSheet({this.urlLauncher});

  final AppUrlLauncher? urlLauncher;

  static Future<void> show(
    BuildContext context, {
    AppUrlLauncher? urlLauncher,
  }) {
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
      builder: (sheetContext) =>
          _LicenseTipsBottomSheet(urlLauncher: urlLauncher),
    );
  }

  Future<void> _openPaymentGuide(BuildContext context) async {
    final launcher = urlLauncher ?? di<AppUrlLauncher>();
    final opened = await PaymentGuideLinks.open(launcher);
    if (!opened && context.mounted) {
      context.showSnackbar(
        context.l10n.licensePaymentGuideLaunchError,
        isError: true,
      );
    }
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
            _LicenseHelpLink(
              key: const Key('license-payment-guide'),
              icon: Icon(
                Icons.menu_book_outlined,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: l10n.licensePaymentGuideLink,
              onPressed: () => _openPaymentGuide(context),
            ),
            const SizedBox(height: 8),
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/contact/presentation/contact_write_button.dart';
import 'package:paga_aqui/features/profile/bloc/contact_us_cubit.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Compact last-resort contact icons for the license paywall.
class LicenseContactRow extends StatelessWidget {
  const LicenseContactRow({
    super.key,
    this.urlLauncher,
    this.contactMessageRepository,
  });

  final AppUrlLauncher? urlLauncher;
  final ContactMessageRepository? contactMessageRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ContactUsCubit(urlLauncher ?? di<AppUrlLauncher>()),
      child: _LicenseContactRowBody(
        contactMessageRepository: contactMessageRepository,
      ),
    );
  }
}

class _LicenseContactRowBody extends StatelessWidget {
  const _LicenseContactRowBody({this.contactMessageRepository});

  final ContactMessageRepository? contactMessageRepository;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final materialColors = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: context.colorScheme.inputHint);

    return BlocListener<ContactUsCubit, ContactUsState>(
      listenWhen: (previous, current) =>
          previous.launchFailure != current.launchFailure &&
          current.launchFailure != null,
      listener: (context, state) {
        context.showSnackbar(l10n.profileContactLaunchError, isError: true);
        context.read<ContactUsCubit>().launchFailureHandled();
      },
      child: BlocBuilder<ContactUsCubit, ContactUsState>(
        buildWhen: (previous, current) =>
            previous.isLaunching != current.isLaunching,
        builder: (context, state) {
          final enabled = !state.isLaunching;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.licenseContactHelpLabel,
                textAlign: TextAlign.center,
                style: labelStyle,
              ),
              const SizedBox(height: 12),
              ContactWriteButton(
                source: ContactMessageSource.license,
                repository: contactMessageRepository,
              ),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children: [
                  _ContactIconButton(
                    iconKey: const Key('license-contact-email'),
                    tooltip: l10n.profileContactEmail,
                    icon: Assets.icons.contactEmail,
                    enabled: enabled,
                    color: materialColors.primary,
                    onPressed: () => context.read<ContactUsCubit>().openEmail(),
                  ),
                  _ContactIconButton(
                    iconKey: const Key('license-contact-telegram'),
                    tooltip: l10n.profileContactTelegram,
                    icon: Assets.icons.contactTelegram,
                    enabled: enabled,
                    color: materialColors.primary,
                    onPressed: () =>
                        context.read<ContactUsCubit>().openTelegram(),
                  ),
                  _ContactIconButton(
                    iconKey: const Key('license-contact-whatsapp'),
                    tooltip: l10n.profileContactWhatsApp,
                    icon: Assets.icons.contactWhatsapp,
                    enabled: enabled,
                    color: materialColors.primary,
                    onPressed: () =>
                        context.read<ContactUsCubit>().openWhatsApp(),
                  ),
                  _ContactIconButton(
                    iconKey: const Key('license-contact-facebook'),
                    tooltip: l10n.profileContactFacebook,
                    icon: Assets.icons.contactFacebook,
                    enabled: enabled,
                    color: materialColors.primary,
                    onPressed: () =>
                        context.read<ContactUsCubit>().openFacebook(),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ContactIconButton extends StatelessWidget {
  const _ContactIconButton({
    required this.iconKey,
    required this.tooltip,
    required this.icon,
    required this.enabled,
    required this.color,
    required this.onPressed,
  });

  final Key iconKey;
  final String tooltip;
  final SvgGenImage icon;
  final bool enabled;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: iconKey,
      tooltip: tooltip,
      onPressed: enabled ? onPressed : null,
      icon: AppSvgIcon(
        asset: icon,
        color: enabled
            ? color
            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38),
        size: 22,
      ),
    );
  }
}

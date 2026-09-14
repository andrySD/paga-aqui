import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/contact/presentation/contact_message_sheet.dart';
import 'package:paga_aqui/features/profile/bloc/contact_us_cubit.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Expandable Profile row: Contact us → Email / Telegram / WhatsApp / Facebook.
class ContactUsSection extends StatelessWidget {
  const ContactUsSection({
    super.key,
    AppUrlLauncher? urlLauncher,
    ContactMessageRepository? contactMessageRepository,
  }) : _urlLauncher = urlLauncher,
       _contactMessageRepository = contactMessageRepository;

  final AppUrlLauncher? _urlLauncher;
  final ContactMessageRepository? _contactMessageRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ContactUsCubit(_urlLauncher ?? di<AppUrlLauncher>()),
      child: _ContactUsBody(
        contactMessageRepository: _contactMessageRepository,
      ),
    );
  }
}

class _ContactUsBody extends StatelessWidget {
  const _ContactUsBody({this.contactMessageRepository});

  final ContactMessageRepository? contactMessageRepository;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final materialColors = Theme.of(context).colorScheme;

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
            previous.isExpanded != current.isExpanded ||
            previous.isLaunching != current.isLaunching,
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                key: const Key('profileContact'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: AppSvgIcon(
                  key: const Key('profileContactIcon'),
                  asset: Assets.icons.contactUs,
                  color: materialColors.primary,
                ),
                title: Text(l10n.profileContact),
                trailing: AnimatedRotation(
                  // Collapsed: same right chevron as other Profile rows.
                  // Expanded: rotate 90° clockwise to point down.
                  turns: state.isExpanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  child: AppSvgIcon(
                    key: const Key('profileContactExpandIcon'),
                    asset: Assets.icons.profileChevronRight,
                    color: materialColors.onSurfaceVariant,
                  ),
                ),
                onTap: () => context.read<ContactUsCubit>().toggleExpanded(),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: state.isExpanded
                    ? Column(
                        key: const Key('profileContactOptions'),
                        children: [
                          _ContactActionTile(
                            key: const Key('profileContactWrite'),
                            iconKey: const Key('profileContactWriteIcon'),
                            icon: Assets.icons.contactUs,
                            title: l10n.contactMessageWriteToUs,
                            enabled: !state.isLaunching,
                            onTap: () => ContactMessageSheet.show(
                              context,
                              source: ContactMessageSource.profile,
                              repository: contactMessageRepository,
                            ),
                          ),
                          _ContactActionTile(
                            key: const Key('profileContactEmail'),
                            iconKey: const Key('profileContactEmailIcon'),
                            icon: Assets.icons.contactEmail,
                            title: l10n.profileContactEmail,
                            enabled: !state.isLaunching,
                            onTap: () =>
                                context.read<ContactUsCubit>().openEmail(),
                          ),
                          _ContactActionTile(
                            key: const Key('profileContactTelegram'),
                            iconKey: const Key('profileContactTelegramIcon'),
                            icon: Assets.icons.contactTelegram,
                            title: l10n.profileContactTelegram,
                            enabled: !state.isLaunching,
                            onTap: () =>
                                context.read<ContactUsCubit>().openTelegram(),
                          ),
                          _ContactActionTile(
                            key: const Key('profileContactWhatsApp'),
                            iconKey: const Key('profileContactWhatsAppIcon'),
                            icon: Assets.icons.contactWhatsapp,
                            title: l10n.profileContactWhatsApp,
                            enabled: !state.isLaunching,
                            onTap: () =>
                                context.read<ContactUsCubit>().openWhatsApp(),
                          ),
                          _ContactActionTile(
                            key: const Key('profileContactFacebook'),
                            iconKey: const Key('profileContactFacebookIcon'),
                            icon: Assets.icons.contactFacebook,
                            title: l10n.profileContactFacebook,
                            enabled: !state.isLaunching,
                            onTap: () =>
                                context.read<ContactUsCubit>().openFacebook(),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ContactActionTile extends StatelessWidget {
  const _ContactActionTile({
    required this.icon,
    required this.iconKey,
    required this.title,
    required this.onTap,
    required this.enabled,
    super.key,
  });

  final SvgGenImage icon;
  final Key iconKey;
  final String title;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final materialColors = Theme.of(context).colorScheme;

    return ListTile(
      enabled: enabled,
      contentPadding: const EdgeInsets.only(left: 28, right: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: AppSvgIcon(
        key: iconKey,
        asset: icon,
        color: materialColors.primary,
      ),
      title: Text(title),
      onTap: enabled ? onTap : null,
    );
  }
}

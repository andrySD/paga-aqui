import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/core/l10n/locale_cubit.dart';
import 'package:paga_aqui/core/theme/theme_cubit.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/components/signed_out_prompt.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/shell/floating_nav_bar.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/app/widgets/attention_badge.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/profile/bloc/creator_alerts_cubit.dart';
import 'package:paga_aqui/features/profile/presentation/contact_us_section.dart';
import 'package:paga_aqui/features/profile/presentation/delete_account_confirm_dialog.dart';
import 'package:paga_aqui/features/profile/presentation/sign_out_confirm_dialog.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Profile tab: account header, options, and sign-out when signed in.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    this.urlLauncher,
    this.contactMessageRepository,
  });

  /// Optional override for tests; production uses DI.
  final AppUrlLauncher? urlLauncher;
  final ContactMessageRepository? contactMessageRepository;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final materialColors = theme.colorScheme;
    final bottomInset =
        MediaQuery.paddingOf(context).bottom + FloatingNavBar.bottomInset + 72;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (!state.isAuthenticated) {
          return SignedOutPrompt(
            title: l10n.navProfile,
            message: l10n.profileSignInPrompt,
          );
        }

        final email = state.user?.email ?? '';

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 24, 16, bottomInset),
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: materialColors.primaryContainer,
                      child: AppSvgIcon(
                        key: const Key('profilePersonIcon'),
                        asset: Assets.icons.profilePerson,
                        color: materialColors.onPrimaryContainer,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.authWelcome,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: materialColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  l10n.navProfile,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: materialColors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                BlocSelector<CreatorAlertsCubit, CreatorAlertsState, bool>(
                  selector: (state) => state.hasAttention,
                  builder: (context, hasAttention) {
                    return _ProfileOptionTile(
                      key: const Key('profileMyPlaces'),
                      iconKey: const Key('profileMyPlacesIcon'),
                      icon: Assets.icons.profileMyPlaces,
                      title: l10n.profileMyPlaces,
                      trailingExtra: hasAttention
                          ? const AttentionBadge()
                          : null,
                      onTap: () => const MyPlacesRoute().push(context),
                    );
                  },
                ),
                ContactUsSection(
                  urlLauncher: urlLauncher,
                  contactMessageRepository: contactMessageRepository,
                ),
                _ProfileOptionTile(
                  key: const Key('profileChangeLanguage'),
                  iconKey: const Key('profileChangeLanguageIcon'),
                  icon: Assets.icons.profileLanguage,
                  title: l10n.profileChangeLanguage,
                  onTap: () => context.read<LocaleCubit>().toggle(
                    currentLocale: Localizations.localeOf(context),
                  ),
                ),
                _ProfileOptionTile(
                  key: const Key('profileSetTheme'),
                  iconKey: const Key('profileSetThemeIcon'),
                  icon: Assets.icons.profileTheme,
                  title: theme.brightness == Brightness.dark
                      ? l10n.profileChangeToLight
                      : l10n.profileChangeToDark,
                  onTap: () => context.read<ThemeCubit>().toggle(
                    currentBrightness: theme.brightness,
                  ),
                ),
                _ProfileOptionTile(
                  key: const Key('profileDeleteAccount'),
                  iconKey: const Key('profileDeleteAccountIcon'),
                  icon: Assets.icons.profileDeleteAccount,
                  title: l10n.profileDeleteAccount,
                  onTap: state.isActionLoading
                      ? null
                      : () => DeleteAccountConfirmDialog.show(context),
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: l10n.authSignOut,
                  isLoading: state.isActionLoading,
                  onPressed: () async {
                    final confirmed = await SignOutConfirmDialog.show(context);
                    if (!context.mounted || confirmed != true) return;
                    context.read<AuthBloc>().add(
                      const AuthEvent.signOutPressed(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileOptionTile extends StatelessWidget {
  const _ProfileOptionTile({
    required this.icon,
    required this.iconKey,
    required this.title,
    super.key,
    this.trailingExtra,
    this.onTap,
  });

  final SvgGenImage icon;
  final Key iconKey;
  final String title;
  final Widget? trailingExtra;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final materialColors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: AppSvgIcon(
        key: iconKey,
        asset: icon,
        color: materialColors.primary,
      ),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingExtra != null) ...[
            trailingExtra!,
            const SizedBox(width: 8),
          ],
          AppSvgIcon(
            asset: Assets.icons.profileChevronRight,
            color: materialColors.onSurfaceVariant,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

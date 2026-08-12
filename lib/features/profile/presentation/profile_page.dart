import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/components/signed_out_prompt.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/shell/floating_nav_bar.dart';
import 'package:paga_aqui/features/app/widgets/attention_badge.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/profile/bloc/creator_alerts_cubit.dart';

/// Profile tab: account header, options, and sign-out when signed in.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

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
                      child: Icon(
                        Icons.person,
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
                      icon: Icons.place_outlined,
                      title: l10n.profileMyPlaces,
                      trailingExtra: hasAttention
                          ? const AttentionBadge()
                          : null,
                      onTap: () => const MyPlacesRoute().push(context),
                    );
                  },
                ),
                _ProfileOptionTile(
                  key: const Key('profileContact'),
                  icon: Icons.mail_outline,
                  title: l10n.profileContact,
                ),
                _ProfileOptionTile(
                  key: const Key('profileChangeLanguage'),
                  icon: Icons.language,
                  title: l10n.profileChangeLanguage,
                ),
                _ProfileOptionTile(
                  key: const Key('profileSetTheme'),
                  icon: Icons.palette_outlined,
                  title: l10n.profileSetTheme,
                ),
                _ProfileOptionTile(
                  key: const Key('profileDeleteAccount'),
                  icon: Icons.delete_outline,
                  title: l10n.profileDeleteAccount,
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: l10n.authSignOut,
                  isLoading: state.isActionLoading,
                  onPressed: () => context.read<AuthBloc>().add(
                    const AuthEvent.signOutPressed(),
                  ),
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
    required this.title,
    super.key,
    this.trailingExtra,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Widget? trailingExtra;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final materialColors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(icon, color: materialColors.primary),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingExtra != null) ...[
            trailingExtra!,
            const SizedBox(width: 8),
          ],
          Icon(Icons.chevron_right, color: materialColors.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  }
}

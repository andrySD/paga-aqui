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
                    return ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        Icons.place_outlined,
                        color: materialColors.primary,
                      ),
                      title: Text(l10n.profileMyPlaces),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasAttention) ...[
                            const AttentionBadge(),
                            const SizedBox(width: 8),
                          ],
                          Icon(
                            Icons.chevron_right,
                            color: materialColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                      onTap: () => const MyPlacesRoute().push(context),
                    );
                  },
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/components/signed_out_prompt.dart';
import 'package:paga_aqui/features/app/shell/floating_nav_bar.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';

/// Profile tab: account when signed in; CTA to auth screen when signed out.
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

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.authWelcome,
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: materialColors.primaryContainer,
                      child: Icon(
                        Icons.person,
                        color: materialColors.onPrimaryContainer,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.authSignedInAs(state.user?.email ?? ''),
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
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
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';

/// Full-screen auth (outside the shell) with Google Sign-In and a back affordance.
class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colorScheme;
    final materialColors = theme.colorScheme;

    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.action != current.action &&
          (current.action.isError || current.action.isData),
      listener: (context, state) {
        if (state.action.isError) {
          context.showSnackbar(
            context.localizeError(code: state.action.errorCode),
            isError: true,
          );
          context.read<AuthBloc>().add(const AuthEvent.actionHandled());
          return;
        }
        if (state.action.isData && state.isAuthenticated) {
          context.showSnackbar(l10n.authSignInSuccess);
          context.read<AuthBloc>().add(const AuthEvent.actionHandled());
          if (context.canPop()) {
            context.pop();
          }
        }
      },
      builder: (context, state) {
        final titleStyle = theme.textTheme.displaySmall?.copyWith(
          fontFamily: FontFamily.fraunces,
          fontWeight: FontWeight.w600,
          height: 1.15,
          letterSpacing: -0.5,
        );
        final subtitleStyle = theme.textTheme.titleMedium?.copyWith(
          fontFamily: FontFamily.fraunces,
          fontWeight: FontWeight.w400,
          height: 1.35,
          color: colors.inputHint,
        );

        return Scaffold(
          appBar: AppBar(
            backgroundColor: materialColors.surface,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: AppSvgIcon(
                asset: Assets.icons.arrowBack,
                color: materialColors.onSurface,
              ),
              tooltip: l10n.authBackTooltip,
              onPressed: state.isActionLoading ? null : () => _onBack(context),
            ),
          ),
          body: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),
                  Text(
                    l10n.authPageTitle,
                    style: titleStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.authPageSubtitle,
                    style: subtitleStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: state.isActionLoading
                          ? null
                          : () => context.read<AuthBloc>().add(
                              const AuthEvent.googleSignInPressed(),
                            ),
                      icon: state.isActionLoading
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: materialColors.onSurface,
                              ),
                            )
                          : Assets.images.googleIcon.svg(width: 24, height: 24),
                      label: Text(l10n.authSignInWithGoogle),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: materialColors.onSurface,
                        side: BorderSide(color: colors.inputBorder),
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

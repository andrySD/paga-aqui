import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';

/// Full-screen auth (outside the shell) with a back affordance.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static const _fieldRadius = 16.0;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit(AuthState state) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (state.isSignUpMode) {
      context.read<AuthBloc>().add(
            AuthEvent.emailSignUpPressed(email: email, password: password),
          );
    } else {
      context.read<AuthBloc>().add(
            AuthEvent.emailSignInPressed(email: email, password: password),
          );
    }
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
  }) {
    final colors = context.colorScheme;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: colors.inputFill,
      labelStyle: TextStyle(color: colors.inputLabel),
      hintStyle: TextStyle(color: colors.inputHint),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide(color: colors.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide(color: colors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide(color: colors.inputFocusedBorder, width: 2),
      ),
    );
  }

  void _onBack() {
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
        final title =
            state.isSignUpMode ? l10n.authSignUpTitle : l10n.authSignInTitle;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: materialColors.surface,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: l10n.authBackTooltip,
              onPressed: state.isActionLoading ? null : _onBack,
            ),
          ),
          body: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.headlineSmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 28),
                            SizedBox(
                              height: 48,
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: state.isActionLoading
                                    ? null
                                    : () => context.read<AuthBloc>().add(
                                          const AuthEvent.googleSignInPressed(),
                                        ),
                                icon: Icon(
                                  Icons.g_mobiledata,
                                  size: 28,
                                  color: materialColors.primary,
                                ),
                                label: Text(l10n.authSignInWithGoogle),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: materialColors.onSurface,
                                  side: BorderSide(color: colors.inputBorder),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(color: colors.inputBorder),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    l10n.authOrDivider,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.inputHint,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: colors.inputBorder),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              enabled: !state.isActionLoading,
                              decoration: _fieldDecoration(
                                label: l10n.authEmailLabel,
                                hint: l10n.authEmailHint,
                              ),
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.isEmpty) {
                                  return l10n.authEmailRequired;
                                }
                                if (!text.contains('@') ||
                                    !text.contains('.')) {
                                  return l10n.authEmailInvalid;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              enabled: !state.isActionLoading,
                              decoration: _fieldDecoration(
                                label: l10n.authPasswordLabel,
                                hint: l10n.authPasswordHint,
                              ),
                              validator: (value) {
                                final text = value ?? '';
                                if (text.isEmpty) {
                                  return l10n.authPasswordRequired;
                                }
                                if (text.length < 6) {
                                  return l10n.authPasswordTooShort;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            PrimaryButton(
                              label: state.isSignUpMode
                                  ? l10n.authSignUpWithEmail
                                  : l10n.authSignInWithEmail,
                              isLoading: state.isActionLoading,
                              onPressed: () => _submit(state),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: state.isActionLoading
                                  ? null
                                  : () => context.read<AuthBloc>().add(
                                        const AuthEvent.signUpModeToggled(),
                                      ),
                              child: Text(
                                state.isSignUpMode
                                    ? l10n.authSwitchToSignIn
                                    : l10n.authSwitchToSignUp,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

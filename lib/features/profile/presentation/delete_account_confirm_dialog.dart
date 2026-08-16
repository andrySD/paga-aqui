import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/dialogs/show_app_dialog.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/profile/bloc/delete_account_dialog_cubit.dart';

/// Confirms permanent account deletion and optional place soft-hide.
class DeleteAccountConfirmDialog {
  const DeleteAccountConfirmDialog._();

  static Future<void> show(BuildContext context) {
    return showAppDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) {
        return BlocProvider(
          create: (_) => DeleteAccountDialogCubit(),
          child: const _DeleteAccountConfirmDialogView(),
        );
      },
    );
  }
}

class _DeleteAccountConfirmDialogView extends StatelessWidget {
  const _DeleteAccountConfirmDialogView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final materialColors = Theme.of(context).colorScheme;

    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.action.isLoading && !current.action.isLoading,
      listener: (context, state) {
        if (state.action.isError) {
          final code = state.action.errorCode;
          context.showSnackbar(
            code.isNotEmpty
                ? context.localizeError(code: code)
                : l10n.errorUnknown,
            isError: true,
          );
          context.read<AuthBloc>().add(const AuthEvent.actionHandled());
          return;
        }
        if (!state.isAuthenticated) {
          Navigator.of(context).pop();
        }
      },
      buildWhen: (previous, current) =>
          previous.action.isLoading != current.action.isLoading,
      builder: (context, authState) {
        final loading = authState.isActionLoading;
        return PopScope(
          canPop: !loading,
          child: AlertDialog(
            title: Text(
              l10n.profileDeleteAccountConfirmTitle,
              textAlign: TextAlign.center,
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.profileDeleteAccountConfirmMessage),
                  const SizedBox(height: 12),
                  BlocBuilder<
                    DeleteAccountDialogCubit,
                    DeleteAccountDialogState
                  >(
                    builder: (context, dialogState) {
                      return CheckboxListTile(
                        key: const Key('profileDeleteAccountHidePlaces'),
                        value: dialogState.hidePlaces,
                        onChanged: loading
                            ? null
                            : (value) {
                                if (value == null) return;
                                context
                                    .read<DeleteAccountDialogCubit>()
                                    .hidePlacesToggled(value);
                              },
                        title: Text(l10n.profileDeleteAccountAlsoRemovePlaces),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      );
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: loading ? null : () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: materialColors.error,
                  foregroundColor: materialColors.onError,
                  disabledBackgroundColor: materialColors.error,
                  disabledForegroundColor: materialColors.onError,
                ),
                onPressed: loading
                    ? null
                    : () {
                        final hidePlaces = context
                            .read<DeleteAccountDialogCubit>()
                            .state
                            .hidePlaces;
                        context.read<AuthBloc>().add(
                          AuthEvent.deleteAccountPressed(
                            hidePlaces: hidePlaces,
                          ),
                        );
                      },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Visibility(
                      visible: !loading,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: Text(l10n.profileDeleteAccountConfirmAction),
                    ),
                    if (loading)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: materialColors.onError,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

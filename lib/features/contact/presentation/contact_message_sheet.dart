import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/di_container.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/contact/bloc/contact_message_bloc.dart';

class ContactMessageSheet extends StatelessWidget {
  const ContactMessageSheet({super.key});

  static const _messageLines = 4;
  static final _phoneAllow = FilteringTextInputFormatter.allow(
    RegExp(r'[0-9+]'),
  );

  static Future<void> show(
    BuildContext context, {
    required ContactMessageSource source,
    ContactMessageRepository? repository,
  }) async {
    final colors = context.colorScheme;
    final sent = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      barrierColor: colors.modalBarrier,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => BlocProvider(
        create: (_) => ContactMessageBloc(
          repository: repository ?? di<ContactMessageRepository>(),
          source: source,
        ),
        child: const ContactMessageSheet(),
      ),
    );
    if (sent == true && context.mounted) {
      context.showSnackbar(context.l10n.contactMessageSuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    final maxBodyHeight = (media.size.height - bottomInset - 36).clamp(
      280.0,
      double.infinity,
    );

    return BlocListener<ContactMessageBloc, ContactMessageState>(
      listenWhen: (previous, current) =>
          !previous.didSucceed && current.didSucceed,
      listener: (context, state) {
        Navigator.of(context).pop(true);
      },
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 16 + bottomInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxBodyHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.contactMessageSheetTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.contactMessageFollowUpHint,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.inputLabel,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.contactMessageLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.inputLabel,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        BlocSelector<
                          ContactMessageBloc,
                          ContactMessageState,
                          bool
                        >(
                          selector: (state) => state.isSubmitting,
                          builder: (context, isSubmitting) {
                            return _ContactMessageField(
                              enabled: !isSubmitting,
                              style: theme.textTheme.bodyLarge,
                              decoration: _fieldDecoration(
                                context: context,
                                colors: colors,
                                hint: l10n.contactMessageHint,
                                maxLines: _messageLines,
                              ),
                              onChanged: (value) =>
                                  context.read<ContactMessageBloc>().add(
                                    ContactMessageEvent.messageChanged(value),
                                  ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.contactMessagePhoneLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.inputLabel,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        BlocBuilder<ContactMessageBloc, ContactMessageState>(
                          buildWhen: (previous, current) =>
                              previous.isSubmitting != current.isSubmitting ||
                              previous.phoneInvalid != current.phoneInvalid,
                          builder: (context, state) {
                            return TextField(
                              key: const Key('contact-message-phone'),
                              enabled: !state.isSubmitting,
                              maxLength: 20,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [_phoneAllow],
                              style: theme.textTheme.bodyLarge,
                              decoration: _fieldDecoration(
                                context: context,
                                colors: colors,
                                hint: l10n.contactMessagePhoneHint,
                                errorText: state.phoneInvalid
                                    ? l10n.contactMessagePhoneInvalid
                                    : null,
                              ),
                              onChanged: (value) => context
                                  .read<ContactMessageBloc>()
                                  .add(ContactMessageEvent.phoneChanged(value)),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.contactMessageEmailLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.inputLabel,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        BlocBuilder<ContactMessageBloc, ContactMessageState>(
                          buildWhen: (previous, current) =>
                              previous.isSubmitting != current.isSubmitting ||
                              previous.emailInvalid != current.emailInvalid,
                          builder: (context, state) {
                            return TextField(
                              key: const Key('contact-message-email'),
                              enabled: !state.isSubmitting,
                              maxLength: 254,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.done,
                              autocorrect: false,
                              style: theme.textTheme.bodyLarge,
                              decoration: _fieldDecoration(
                                context: context,
                                colors: colors,
                                hint: l10n.contactMessageEmailHint,
                                errorText: state.emailInvalid
                                    ? l10n.contactMessageEmailInvalid
                                    : null,
                              ),
                              onChanged: (value) => context
                                  .read<ContactMessageBloc>()
                                  .add(ContactMessageEvent.emailChanged(value)),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                BlocBuilder<ContactMessageBloc, ContactMessageState>(
                  buildWhen: (previous, current) =>
                      previous.errorCode != current.errorCode,
                  builder: (context, state) {
                    final code = state.errorCode;
                    if (code == null) return const SizedBox(height: 16);
                    return Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 16),
                      child: Text(
                        key: const Key('contact-message-error'),
                        context.localizeError(code: code),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    );
                  },
                ),
                BlocBuilder<ContactMessageBloc, ContactMessageState>(
                  buildWhen: (previous, current) =>
                      previous.canSubmit != current.canSubmit ||
                      previous.isSubmitting != current.isSubmitting,
                  builder: (context, state) {
                    return PrimaryButton(
                      key: const Key('contact-message-submit'),
                      label: l10n.contactMessageSubmit,
                      isLoading: state.isSubmitting,
                      isDisabled: !state.canSubmit,
                      onPressed: state.canSubmit
                          ? () => context.read<ContactMessageBloc>().add(
                              const ContactMessageEvent.submitted(),
                            )
                          : null,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required BuildContext context,
    required AppColorScheme colors,
    required String hint,
    String? errorText,
    int maxLines = 1,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final errorColor = Theme.of(context).colorScheme.error;
    final radius = BorderRadius.circular(16);
    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: textTheme.bodyLarge?.copyWith(color: colors.inputHint),
      errorText: errorText,
      errorStyle: textTheme.bodySmall?.copyWith(color: errorColor),
      filled: true,
      fillColor: colors.inputFill,
      counterText: '',
      isDense: true,
      contentPadding: EdgeInsets.fromLTRB(
        16,
        maxLines > 1 ? 14 : 16,
        maxLines > 1 ? 22 : 16,
        maxLines > 1 ? 14 : 16,
      ),
      border: border(colors.inputBorder),
      enabledBorder: border(colors.inputBorder),
      disabledBorder: border(colors.inputBorder.withValues(alpha: 0.5)),
      focusedBorder: border(colors.inputFocusedBorder, width: 1.5),
      errorBorder: border(errorColor),
      focusedErrorBorder: border(errorColor, width: 1.5),
    );
  }
}

class _ContactMessageField extends StatefulWidget {
  const _ContactMessageField({
    required this.enabled,
    required this.style,
    required this.decoration,
    required this.onChanged,
  });

  final bool enabled;
  final TextStyle? style;
  final InputDecoration decoration;
  final ValueChanged<String> onChanged;

  @override
  State<_ContactMessageField> createState() => _ContactMessageFieldState();
}

class _ContactMessageFieldState extends State<_ContactMessageField> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        trackVisibility: true,
        interactive: true,
        child: TextField(
          key: const Key('contact-message-field'),
          enabled: widget.enabled,
          scrollController: _scrollController,
          minLines: ContactMessageSheet._messageLines,
          maxLines: ContactMessageSheet._messageLines,
          maxLength: 2000,
          textInputAction: TextInputAction.newline,
          textAlignVertical: TextAlignVertical.top,
          style: widget.style,
          decoration: widget.decoration,
          onChanged: widget.onChanged,
        ),
      ),
    );
  }
}

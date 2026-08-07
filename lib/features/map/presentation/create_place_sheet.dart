import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';

/// Bottom sheet to collect place title and description before saving.
class CreatePlaceSheet extends StatefulWidget {
  const CreatePlaceSheet({
    required this.lat,
    required this.lng,
    super.key,
  });

  final double lat;
  final double lng;

  static Future<void> show(
    BuildContext context, {
    required double lat,
    required double lng,
  }) {
    final bloc = context.read<MapBloc>();
    final colors = context.colorScheme;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      elevation: 8,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return BlocProvider.value(
          value: bloc,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(sheetContext).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.navBarShadow,
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: CreatePlaceSheet(lat: lat, lng: lng),
          ),
        );
      },
    );
  }

  @override
  State<CreatePlaceSheet> createState() => _CreatePlaceSheetState();
}

class _CreatePlaceSheetState extends State<CreatePlaceSheet> {
  static const _fieldRadius = 16.0;

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final ScrollController _scrollController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<MapBloc>().add(
          MapEvent.savePlaceRequested(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            lat: widget.lat,
            lng: widget.lng,
          ),
        );
  }

  InputDecoration _fieldDecoration({
    required AppColorScheme colors,
    required String hint,
    required TextTheme textTheme,
    int maxLines = 1,
  }) {
    final radius = BorderRadius.circular(_fieldRadius);
    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: textTheme.bodyLarge?.copyWith(color: colors.inputHint),
      filled: true,
      fillColor: colors.inputFill,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: maxLines > 1 ? 14 : 16,
      ),
      border: border(colors.inputBorder),
      enabledBorder: border(colors.inputBorder),
      disabledBorder: border(colors.inputBorder.withValues(alpha: 0.5)),
      focusedBorder: border(colors.inputFocusedBorder, width: 1.5),
      errorBorder: border(Theme.of(context).colorScheme.error),
      focusedErrorBorder: border(
        Theme.of(context).colorScheme.error,
        width: 1.5,
      ),
    );
  }

  Widget _fieldLabel(String text, AppColorScheme colors, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: textTheme.labelLarge?.copyWith(
          color: colors.inputLabel,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return BlocConsumer<MapBloc, MapState>(
      listenWhen: (previous, current) =>
          previous.placeSave != current.placeSave,
      listener: (context, state) {
        final save = state.placeSave;
        if (save.isError) {
          final code = save.errorCode;
          final message = code.isNotEmpty
              ? context.localizeError(code: code)
              : l10n.mapPlaceSaveError;
          context.showSnackbar(message, isError: true);
          context.read<MapBloc>().add(const MapEvent.savePlaceHandled());
          return;
        }
        if (save.isData) {
          context.showSnackbar(l10n.mapPlaceSaveSuccess);
          context.read<MapBloc>().add(const MapEvent.savePlaceHandled());
          Navigator.of(context).pop();
        }
      },
      buildWhen: (previous, current) =>
          previous.placeSave.isLoading != current.placeSave.isLoading,
      builder: (context, state) {
        final isSaving = state.placeSave.isLoading;

        return Padding(
          padding: EdgeInsets.fromLTRB(28, 12, 12, 24 + bottomInset),
          child: Form(
            key: _formKey,
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              trackVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.only(right: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: colors.inputHint.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(
                      l10n.createPlaceSheetTitle,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _fieldLabel(l10n.placeTitleLabel, colors, textTheme),
                    TextFormField(
                      controller: _titleController,
                      enabled: !isSaving,
                      textInputAction: TextInputAction.next,
                      textAlignVertical: TextAlignVertical.center,
                      style: textTheme.bodyLarge,
                      decoration: _fieldDecoration(
                        colors: colors,
                        hint: l10n.placeTitleHint,
                        textTheme: textTheme,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.placeTitleRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _fieldLabel(l10n.placeDescriptionLabel, colors, textTheme),
                    TextFormField(
                      controller: _descriptionController,
                      enabled: !isSaving,
                      maxLines: 4,
                      minLines: 3,
                      textInputAction: TextInputAction.newline,
                      textAlignVertical: TextAlignVertical.top,
                      style: textTheme.bodyLarge,
                      decoration: _fieldDecoration(
                        colors: colors,
                        hint: l10n.placeDescriptionHint,
                        textTheme: textTheme,
                        maxLines: 4,
                      ),
                    ),
                    const SizedBox(height: 28),
                    PrimaryButton(
                      label: l10n.save,
                      isLoading: isSaving,
                      onPressed: _onSave,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/theme/app_color_scheme.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/auth/bloc/auth_bloc.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';
import 'package:paga_aqui/features/map/components/place_form_types/bloc/place_form_types_cubit.dart';
import 'package:paga_aqui/features/map/presentation/place_type_chip.dart';
import 'package:paga_aqui/features/map/presentation/place_type_l10n.dart';
import 'package:paga_aqui/features/map/presentation/place_type_picker_sheet.dart';
import 'package:paga_aqui/features/profile/my_places/bloc/my_places_bloc.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Bottom sheet to create or edit a place (title, description, types).
class PlaceFormSheet extends StatefulWidget {
  const PlaceFormSheet.create({required this.lat, required this.lng, super.key})
    : place = null;

  PlaceFormSheet.edit({required Place place, super.key})
    : place = place,
      lat = place.lat,
      lng = place.lng;

  final Place? place;
  final double lat;
  final double lng;

  bool get isEditing => place != null;

  static Future<void> showCreate(
    BuildContext context, {
    required double lat,
    required double lng,
  }) {
    final bloc = context.read<MapBloc>();
    return _show(
      context,
      wrap: (child) => BlocProvider.value(value: bloc, child: child),
      child: PlaceFormSheet.create(lat: lat, lng: lng),
    ).whenComplete(() {
      if (bloc.isClosed) return;
      final hasDraft = bloc.state.places.any(
        (place) => place.id == MapBloc.createDraftPlaceId,
      );
      if (hasDraft) {
        bloc.add(const MapEvent.createDraftCleared());
      }
    });
  }

  static Future<void> showEdit(BuildContext context, {required Place place}) {
    final bloc = context.read<MyPlacesBloc>();
    return _show(
      context,
      wrap: (child) => BlocProvider.value(value: bloc, child: child),
      child: PlaceFormSheet.edit(place: place),
    );
  }

  static Future<void> _show(
    BuildContext context, {
    required Widget Function(Widget child) wrap,
    required Widget child,
  }) {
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
        return wrap(
          DecoratedBox(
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
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<PlaceFormSheet> createState() => _PlaceFormSheetState();
}

class _PlaceFormSheetState extends State<PlaceFormSheet> {
  static const _fieldRadius = 16.0;

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final ScrollController _scrollController;
  late final PlaceFormTypesCubit _typesCubit;
  final _formKey = GlobalKey<FormState>();
  final _titleModerationError = ValueNotifier<String?>(null);
  final _descriptionModerationError = ValueNotifier<String?>(null);

  static bool _isContentModerationError(String code) {
    return switch (AppError.fromCode(code)) {
      AppError.contentBlockedTitle ||
      AppError.contentBlockedDescription ||
      AppError.contentBlockedBoth => true,
      _ => false,
    };
  }

  @override
  void initState() {
    super.initState();
    final place = widget.place;
    _titleController = TextEditingController(text: place?.title ?? '');
    _descriptionController = TextEditingController(
      text: place?.description ?? '',
    );
    _scrollController = ScrollController();
    _typesCubit = PlaceFormTypesCubit(initial: place?.types ?? const []);
    _titleController.addListener(_clearTitleModerationError);
    _descriptionController.addListener(_clearDescriptionModerationError);
  }

  @override
  void dispose() {
    _titleController.removeListener(_clearTitleModerationError);
    _descriptionController.removeListener(_clearDescriptionModerationError);
    _titleController.dispose();
    _descriptionController.dispose();
    _scrollController.dispose();
    _titleModerationError.dispose();
    _descriptionModerationError.dispose();
    _typesCubit.close();
    super.dispose();
  }

  void _clearTitleModerationError() {
    if (_titleModerationError.value != null) {
      _titleModerationError.value = null;
    }
  }

  void _clearDescriptionModerationError() {
    if (_descriptionModerationError.value != null) {
      _descriptionModerationError.value = null;
    }
  }

  void _clearModerationErrors() {
    _clearTitleModerationError();
    _clearDescriptionModerationError();
  }

  void _onSave() {
    _clearModerationErrors();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final types = _typesCubit.state.types;
    final place = widget.place;
    if (place != null) {
      context.read<MyPlacesBloc>().add(
        MyPlacesEvent.updatePlaceRequested(
          id: place.id,
          title: title,
          description: description,
          lat: place.lat,
          lng: place.lng,
          types: types,
        ),
      );
      return;
    }
    context.read<MapBloc>().add(
      MapEvent.savePlaceRequested(
        title: title,
        description: description,
        lat: widget.lat,
        lng: widget.lng,
        types: types,
      ),
    );
  }

  void _onSaveError({
    required String code,
    required String fallbackMessage,
  }) {
    final message = code.isNotEmpty
        ? context.localizeError(code: code)
        : fallbackMessage;
    if (code.isNotEmpty && AppError.fromCode(code) == AppError.userBanned) {
      // Capture before pop — sheet context is disposed after.
      final messenger = ScaffoldMessenger.of(context);
      final colors = context.colorScheme;
      context.read<AuthBloc>().add(const AuthEvent.banned());
      Navigator.of(context).pop();
      const MapRoute().go(context);
      messenger.showAppSnackbar(message, isError: true, colors: colors);
      return;
    }
    if (code.isNotEmpty && _isContentModerationError(code)) {
      final l10n = context.l10n;
      final error = AppError.fromCode(code);
      final showTitle = switch (error) {
        AppError.contentBlockedDescription => false,
        _ => true,
      };
      final showDescription = switch (error) {
        AppError.contentBlockedDescription ||
        AppError.contentBlockedBoth => true,
        _ => false,
      };
      if (showTitle) {
        _titleModerationError.value = l10n.errorContentBlockedTitle;
      }
      if (showDescription) {
        _descriptionModerationError.value =
            l10n.errorContentBlockedDescription;
      }
      return;
    }
    context.showSnackbar(message, isError: true);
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
      // Keep maxLength enforcement without the "0/80" counter (saves layout space).
      counterText: '',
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

  Widget _fieldLabel(
    String text,
    AppColorScheme colors,
    TextTheme textTheme, {
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: textTheme.labelLarge?.copyWith(
              color: colors.inputLabel,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(color: colors.inputHint),
            ),
          ],
        ],
      ),
    );
  }

  Widget _typesField({required bool isSaving}) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<PlaceFormTypesCubit, PlaceFormTypesState>(
      builder: (context, typesState) {
        final hasTypes = typesState.types.isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: colors.inputFill.withValues(alpha: isSaving ? 0.5 : 1),
              borderRadius: BorderRadius.circular(_fieldRadius),
              child: InkWell(
                key: const Key('placeTypesSelectField'),
                onTap: isSaving
                    ? null
                    : () => PlaceTypePickerSheet.show(context),
                borderRadius: BorderRadius.circular(_fieldRadius),
                child: Ink(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_fieldRadius),
                    border: Border.all(color: colors.inputBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            hasTypes
                                ? l10n.placeTypesEdit
                                : l10n.placeTypesSelect,
                            style: textTheme.bodyMedium?.copyWith(
                              color: hasTypes
                                  ? colors.inputLabel
                                  : colors.inputHint,
                            ),
                          ),
                        ),
                        AppSvgIcon(
                          asset: Assets.icons.profileChevronRight,
                          color: colors.inputHint,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (hasTypes) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final type in typesState.types)
                    PlaceTypeChip(
                      key: ValueKey('place-type-preview-${type.wireValue}'),
                      label: placeTypeLabel(l10n, type),
                      selected: true,
                      onDeleted: isSaving
                          ? null
                          : () => context.read<PlaceFormTypesCubit>().toggled(
                              type,
                            ),
                      deleteSemanticsLabel: l10n.placeTypeRemoveSemantics(
                        placeTypeLabel(l10n, type),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _formBody({required bool isSaving}) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    // Outer padding is 12+24; keep the sheet inside the visible area so the
    // inner list can scroll and Save/Cancel stay pinned.
    final maxBodyHeight = (media.size.height - bottomInset - 36).clamp(
      200.0,
      double.infinity,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(28, 12, 12, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxBodyHeight),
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
                widget.isEditing
                    ? l10n.editPlaceSheetTitle
                    : l10n.createPlaceSheetTitle,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              Flexible(
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(right: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _fieldLabel(l10n.placeTitleLabel, colors, textTheme),
                        ValueListenableBuilder<String?>(
                          valueListenable: _titleModerationError,
                          builder: (context, moderationError, _) {
                            return TextFormField(
                              controller: _titleController,
                              enabled: !isSaving,
                              maxLength: 80,
                              textInputAction: TextInputAction.next,
                              textAlignVertical: TextAlignVertical.center,
                              style: textTheme.bodyLarge,
                              decoration: _fieldDecoration(
                                colors: colors,
                                hint: l10n.placeTitleHint,
                                textTheme: textTheme,
                              ).copyWith(errorText: moderationError),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return l10n.placeTitleRequired;
                                }
                                if (value.trim().length > 80) {
                                  return l10n.placeTitleTooLong;
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _fieldLabel(
                          l10n.placeDescriptionLabel,
                          colors,
                          textTheme,
                        ),
                        ValueListenableBuilder<String?>(
                          valueListenable: _descriptionModerationError,
                          builder: (context, moderationError, _) {
                            return TextFormField(
                              controller: _descriptionController,
                              enabled: !isSaving,
                              maxLength: 500,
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
                              ).copyWith(errorText: moderationError),
                              validator: (value) {
                                if (value != null &&
                                    value.trim().length > 500) {
                                  return l10n.placeDescriptionTooLong;
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _fieldLabel(
                          l10n.placeTypesLabel,
                          colors,
                          textTheme,
                          subtitle: l10n.placeTypesSubtitle,
                        ),
                        _typesField(isSaving: isSaving),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: l10n.save,
                isLoading: isSaving,
                onPressed: _onSave,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _typesCubit,
      child: widget.isEditing
          ? BlocConsumer<MyPlacesBloc, MyPlacesState>(
              listenWhen: (previous, current) =>
                  previous.placeSave != current.placeSave,
              listener: (context, state) {
                final save = state.placeSave;
                final l10n = context.l10n;
                if (save.isError) {
                  _onSaveError(
                    code: save.errorCode,
                    fallbackMessage: l10n.placeUpdateError,
                  );
                  context.read<MyPlacesBloc>().add(
                    const MyPlacesEvent.updatePlaceHandled(),
                  );
                  return;
                }
                if (save.isData) {
                  context.showSnackbar(l10n.placeUpdateSuccess);
                  context.read<MyPlacesBloc>().add(
                    const MyPlacesEvent.updatePlaceHandled(),
                  );
                  Navigator.of(context).pop();
                }
              },
              buildWhen: (previous, current) =>
                  previous.placeSave.isLoading != current.placeSave.isLoading,
              builder: (context, state) =>
                  _formBody(isSaving: state.placeSave.isLoading),
            )
          : BlocConsumer<MapBloc, MapState>(
              listenWhen: (previous, current) =>
                  previous.placeSave != current.placeSave,
              listener: (context, state) {
                final save = state.placeSave;
                final l10n = context.l10n;
                if (save.isError) {
                  _onSaveError(
                    code: save.errorCode,
                    fallbackMessage: l10n.mapPlaceSaveError,
                  );
                  context.read<MapBloc>().add(
                    const MapEvent.savePlaceHandled(),
                  );
                  return;
                }
                if (save.isData) {
                  context.showSnackbar(l10n.mapPlaceSaveSuccess);
                  context.read<MapBloc>().add(
                    const MapEvent.savePlaceHandled(),
                  );
                  Navigator.of(context).pop();
                }
              },
              buildWhen: (previous, current) =>
                  previous.placeSave.isLoading != current.placeSave.isLoading,
              builder: (context, state) =>
                  _formBody(isSaving: state.placeSave.isLoading),
            ),
    );
  }
}

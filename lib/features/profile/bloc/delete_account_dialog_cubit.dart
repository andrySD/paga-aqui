import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'delete_account_dialog_cubit.freezed.dart';
part 'delete_account_dialog_state.dart';

/// Checkbox state for the delete-account confirmation dialog.
class DeleteAccountDialogCubit extends Cubit<DeleteAccountDialogState> {
  DeleteAccountDialogCubit() : super(const DeleteAccountDialogState());

  void hidePlacesToggled(bool value) {
    if (state.hidePlaces == value) return;
    emit(state.copyWith(hidePlaces: value));
  }
}

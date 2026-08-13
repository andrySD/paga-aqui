part of 'delete_account_dialog_cubit.dart';

@freezed
abstract class DeleteAccountDialogState with _$DeleteAccountDialogState {
  const factory DeleteAccountDialogState({@Default(false) bool hidePlaces}) =
      _DeleteAccountDialogState;
}

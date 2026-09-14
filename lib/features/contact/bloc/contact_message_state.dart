part of 'contact_message_bloc.dart';

@freezed
abstract class ContactMessageState with _$ContactMessageState {
  const factory ContactMessageState({
    @Default('') String message,
    @Default('') String phone,
    @Default('') String email,
    @Default(false) bool isSubmitting,
    @Default(false) bool emailInvalid,
    @Default(false) bool phoneInvalid,
    String? errorCode,
    @Default(false) bool didSucceed,
  }) = _ContactMessageState;

  const ContactMessageState._();

  bool get canSubmit => !isSubmitting && message.trim().isNotEmpty;
}

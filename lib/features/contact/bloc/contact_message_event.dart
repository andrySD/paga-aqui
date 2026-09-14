part of 'contact_message_bloc.dart';

@freezed
abstract class ContactMessageEvent with _$ContactMessageEvent {
  const factory ContactMessageEvent.messageChanged(String value) =
      _ContactMessageEventMessageChanged;

  const factory ContactMessageEvent.phoneChanged(String value) =
      _ContactMessageEventPhoneChanged;

  const factory ContactMessageEvent.emailChanged(String value) =
      _ContactMessageEventEmailChanged;

  const factory ContactMessageEvent.submitted() = _ContactMessageEventSubmitted;

  const factory ContactMessageEvent.failureHandled() =
      _ContactMessageEventFailureHandled;
}

part of 'contact_us_cubit.dart';

/// Which contact channel failed to open.
enum ContactUsChannel { email, telegram, whatsapp, facebook }

@freezed
abstract class ContactUsState with _$ContactUsState {
  const factory ContactUsState({
    @Default(false) bool isExpanded,
    @Default(false) bool isLaunching,
    ContactUsChannel? launchFailure,
  }) = _ContactUsState;
}

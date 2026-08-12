import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/url_launcher/app_url_launcher.dart';
import 'package:paga_aqui/features/profile/contact/contact_us_links.dart';

part 'contact_us_cubit.freezed.dart';
part 'contact_us_state.dart';

/// Expand/collapse and launch contact actions for the Profile contact row.
class ContactUsCubit extends Cubit<ContactUsState> {
  ContactUsCubit(this._launcher) : super(const ContactUsState());

  final AppUrlLauncher _launcher;

  void toggleExpanded() {
    emit(
      state.copyWith(
        isExpanded: !state.isExpanded,
        launchFailure: null,
      ),
    );
  }

  void collapse() {
    if (!state.isExpanded && state.launchFailure == null) return;
    emit(state.copyWith(isExpanded: false, launchFailure: null));
  }

  Future<void> openEmail() => _open(ContactUsChannel.email);

  Future<void> openTelegram() => _open(ContactUsChannel.telegram);

  void launchFailureHandled() {
    if (state.launchFailure == null) return;
    emit(state.copyWith(launchFailure: null));
  }

  Future<void> _open(ContactUsChannel channel) async {
    if (state.isLaunching) return;

    emit(state.copyWith(isLaunching: true, launchFailure: null));

    final uri = switch (channel) {
      ContactUsChannel.email => ContactUsLinks.emailUri,
      ContactUsChannel.telegram => ContactUsLinks.telegramUri,
    };

    var launched = false;
    try {
      final canLaunch = await _launcher.canLaunch(uri);
      if (canLaunch) {
        launched = await _launcher.launch(uri);
      }
    } catch (_) {
      launched = false;
    }

    if (isClosed) return;

    if (launched) {
      emit(
        state.copyWith(
          isLaunching: false,
          isExpanded: false,
          launchFailure: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isLaunching: false,
        launchFailure: channel,
      ),
    );
  }
}

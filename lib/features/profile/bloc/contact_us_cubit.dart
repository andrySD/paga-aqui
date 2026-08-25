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
    emit(state.copyWith(isExpanded: !state.isExpanded, launchFailure: null));
  }

  void collapse() {
    if (!state.isExpanded && state.launchFailure == null) return;
    emit(state.copyWith(isExpanded: false, launchFailure: null));
  }

  Future<void> openEmail() =>
      _open(ContactUsChannel.email, [ContactUsLinks.emailUri]);

  /// Prefer the native Telegram app (`tg://`), then fall back to `https://t.me/…`.
  Future<void> openTelegram() => _open(ContactUsChannel.telegram, [
    ContactUsLinks.telegramAppUri,
    ContactUsLinks.telegramWebUri,
  ]);

  Future<void> openWhatsApp() =>
      _open(ContactUsChannel.whatsapp, [ContactUsLinks.whatsappUri]);

  Future<void> openFacebook() =>
      _open(ContactUsChannel.facebook, [ContactUsLinks.facebookUri]);

  void launchFailureHandled() {
    if (state.launchFailure == null) return;
    emit(state.copyWith(launchFailure: null));
  }

  Future<void> _open(ContactUsChannel channel, List<Uri> uris) async {
    if (state.isLaunching) return;

    emit(state.copyWith(isLaunching: true, launchFailure: null));

    var launched = false;
    try {
      for (final uri in uris) {
        launched = await _tryLaunch(uri);
        if (launched) break;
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

    emit(state.copyWith(isLaunching: false, launchFailure: channel));
  }

  Future<bool> _tryLaunch(Uri uri) async {
    final canLaunch = await _launcher.canLaunch(uri);
    if (!canLaunch) return false;
    return _launcher.launch(uri);
  }
}

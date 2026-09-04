import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/share/app_share.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/features/map/place_share_text.dart';
import 'package:paga_aqui/features/map/presentation/place_type_l10n.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

part 'place_share_cubit.freezed.dart';
part 'place_share_state.dart';

class PlaceShareCubit extends Cubit<PlaceShareState> {
  PlaceShareCubit(this._appShare) : super(const PlaceShareState());

  final AppShare _appShare;

  Future<void> share(Place place, AppLocalizations l10n) async {
    if (state.isSharing) return;

    emit(state.copyWith(isSharing: true, shareFailure: false));

    AppShareResult result;
    try {
      final message = formatPlaceShareMessage(
        title: place.title,
        typeLabels: [
          for (final type in place.types) placeTypeLabel(l10n, type),
        ],
        latitude: place.lat,
        longitude: place.lng,
        attribution: l10n.placeShareAttribution,
      );
      result = await _appShare.shareText(message);
    } catch (_) {
      result = AppShareResult.unavailable;
    }

    if (isClosed) return;
    emit(
      state.copyWith(
        isSharing: false,
        shareFailure: result == AppShareResult.unavailable,
      ),
    );
  }

  void shareFailureHandled() {
    if (!state.shareFailure) return;
    emit(state.copyWith(shareFailure: false));
  }
}

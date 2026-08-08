import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

part 'creator_alerts_cubit.freezed.dart';
part 'creator_alerts_state.dart';

/// Tracks whether the signed-in user owns any place above the report threshold.
class CreatorAlertsCubit extends Cubit<CreatorAlertsState> {
  CreatorAlertsCubit(this._repository) : super(const CreatorAlertsState()) {
    _placesSubscription = _repository.changes.listen((_) => refresh());
  }

  final PlacesRepository _repository;
  late final StreamSubscription<PlacesChange> _placesSubscription;

  @override
  Future<void> close() async {
    await _placesSubscription.cancel();
    return super.close();
  }

  void authChanged({String? userId}) {
    if (userId == null || userId.isEmpty) {
      emit(const CreatorAlertsState());
      return;
    }
    emit(state.copyWith(userId: userId));
    refresh();
  }

  Future<void> refresh() async {
    final userId = state.userId;
    if (userId == null || userId.isEmpty) {
      if (state.hasAttention) {
        emit(state.copyWith(hasAttention: false));
      }
      return;
    }

    final places = await _repository.loadCached();
    if (isClosed || state.userId != userId) return;

    final hasAttention = places.any(
      (place) =>
          place.createdBy == userId &&
          !place.isHidden &&
          place.needsCreatorAttention,
    );
    if (hasAttention != state.hasAttention) {
      emit(state.copyWith(hasAttention: hasAttention));
    }
  }
}

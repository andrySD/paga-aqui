import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

part 'place_report_cubit.freezed.dart';
part 'place_report_state.dart';

class PlaceReportCubit extends Cubit<PlaceReportState> {
  PlaceReportCubit(this._repository) : super(const PlaceReportState());

  final PlacesRepository _repository;

  Future<void> report(String placeId) async {
    if (state.report.isLoading) return;
    emit(state.copyWith(report: const UnionState.loading()));
    final result = await _repository.report(placeId);
    emit(state.copyWith(report: result));
  }

  void handled() {
    emit(const PlaceReportState());
  }
}

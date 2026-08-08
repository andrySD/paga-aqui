part of 'place_report_cubit.dart';

@freezed
abstract class PlaceReportState with _$PlaceReportState {
  const factory PlaceReportState({
    @Default(UnionState<Place>.initial()) UnionState<Place> report,
  }) = _PlaceReportState;
}

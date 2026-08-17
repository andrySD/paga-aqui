part of 'place_form_types_cubit.dart';

@freezed
abstract class PlaceFormTypesState with _$PlaceFormTypesState {
  const PlaceFormTypesState._();

  const factory PlaceFormTypesState({
    @Default([]) List<PlaceType> types,
    @Default(PlaceTypeCategory.food) PlaceTypeCategory category,
  }) = _PlaceFormTypesState;

  List<PlaceType> get visibleTypes => PlaceType.inCategory(category);

  int countIn(PlaceTypeCategory value) {
    var n = 0;
    for (final type in types) {
      if (type.category == value) n++;
    }
    return n;
  }
}

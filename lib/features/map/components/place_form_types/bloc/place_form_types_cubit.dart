import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/data/models/place/place_type.dart';

part 'place_form_types_cubit.freezed.dart';
part 'place_form_types_state.dart';

/// Draft multi-select of [PlaceType] for [PlaceFormSheet].
class PlaceFormTypesCubit extends Cubit<PlaceFormTypesState> {
  PlaceFormTypesCubit({List<PlaceType> initial = const []})
    : super(
        PlaceFormTypesState(
          types: List<PlaceType>.from(initial),
          category: initial.isEmpty
              ? PlaceTypeCategory.food
              : initial.first.category,
        ),
      );

  void categoryChanged(PlaceTypeCategory category) {
    if (state.category == category) return;
    emit(state.copyWith(category: category));
  }

  void toggled(PlaceType type) {
    final selected = state.types.toSet();
    if (!selected.add(type)) {
      selected.remove(type);
    }
    emit(
      state.copyWith(
        types: [
          for (final value in PlaceType.values)
            if (selected.contains(value)) value,
        ],
      ),
    );
  }
}

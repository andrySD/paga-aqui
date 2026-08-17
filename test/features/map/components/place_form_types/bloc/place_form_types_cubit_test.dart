import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/models/place/place_type.dart';
import 'package:paga_aqui/features/map/components/place_form_types/bloc/place_form_types_cubit.dart';

void main() {
  test(
    'toggled adds in enum order and ignores a second add of the same type',
    () {
      final cubit = PlaceFormTypesCubit();
      cubit.toggled(PlaceType.otherServices);
      cubit.toggled(PlaceType.market);
      expect(cubit.state.types, [PlaceType.market, PlaceType.otherServices]);
      cubit.close();
    },
  );

  test('toggled removes an existing type and can empty the selection', () {
    final cubit = PlaceFormTypesCubit(
      initial: const [PlaceType.cafe, PlaceType.fastFood],
    );
    cubit.toggled(PlaceType.cafe);
    expect(cubit.state.types, [PlaceType.fastFood]);
    cubit.toggled(PlaceType.fastFood);
    expect(cubit.state.types, isEmpty);
    cubit.close();
  });

  test('starts on food unless initial types belong to another group', () {
    final empty = PlaceFormTypesCubit();
    expect(empty.state.category, PlaceTypeCategory.food);
    empty.close();

    final shopping = PlaceFormTypesCubit(initial: const [PlaceType.market]);
    expect(shopping.state.category, PlaceTypeCategory.shopping);
    shopping.close();
  });

  test('changing category keeps types selected in other groups', () {
    final cubit = PlaceFormTypesCubit(initial: const [PlaceType.cafe]);
    cubit.toggled(PlaceType.restaurant);
    cubit.categoryChanged(PlaceTypeCategory.shopping);
    expect(cubit.state.category, PlaceTypeCategory.shopping);
    expect(cubit.state.visibleTypes, isNot(contains(PlaceType.cafe)));
    cubit.toggled(PlaceType.market);
    expect(cubit.state.types, [
      PlaceType.restaurant,
      PlaceType.cafe,
      PlaceType.market,
    ]);
    expect(cubit.state.countIn(PlaceTypeCategory.food), 2);
    expect(cubit.state.countIn(PlaceTypeCategory.shopping), 1);
    expect(cubit.state.countIn(PlaceTypeCategory.services), 0);
    cubit.close();
  });
}

/// Top-level grouping for [PlaceType] chips and the map filter.
enum PlaceTypeCategory { food, shopping, services }

/// Closed set of place types persisted on [Place] and used for the map filter.
enum PlaceType {
  restaurant('restaurant', PlaceTypeCategory.food),
  cafe('cafe', PlaceTypeCategory.food),
  fastFood('fast_food', PlaceTypeCategory.food),
  bakery('bakery', PlaceTypeCategory.food),
  iceCream('ice_cream', PlaceTypeCategory.food),
  bar('bar', PlaceTypeCategory.food),
  preparedFood('prepared_food', PlaceTypeCategory.food),
  market('market', PlaceTypeCategory.shopping),
  foodStore('food_store', PlaceTypeCategory.shopping),
  butcher('butcher', PlaceTypeCategory.shopping),
  personalCare('personal_care', PlaceTypeCategory.shopping),
  pharmacy('pharmacy', PlaceTypeCategory.shopping),
  clothing('clothing', PlaceTypeCategory.shopping),
  electronics('electronics', PlaceTypeCategory.shopping),
  hardware('hardware', PlaceTypeCategory.shopping),
  homeGoods('home_goods', PlaceTypeCategory.shopping),
  generalStore('general_store', PlaceTypeCategory.shopping),
  crafts('crafts', PlaceTypeCategory.shopping),
  beauty('beauty', PlaceTypeCategory.services),
  repairs('repairs', PlaceTypeCategory.services),
  techServices('tech_services', PlaceTypeCategory.services),
  automotive('automotive', PlaceTypeCategory.services),
  laundry('laundry', PlaceTypeCategory.services),
  transport('transport', PlaceTypeCategory.services),
  professionalServices('professional_services', PlaceTypeCategory.services),
  otherServices('other_services', PlaceTypeCategory.services),
  lodging('lodging', PlaceTypeCategory.services);

  const PlaceType(this.wireValue, this.category);

  final String wireValue;
  final PlaceTypeCategory category;

  static List<PlaceType> inCategory(PlaceTypeCategory category) => [
    for (final type in values)
      if (type.category == category) type,
  ];

  static PlaceType? tryParse(Object? value) {
    if (value is! String) return null;
    for (final type in PlaceType.values) {
      if (type.wireValue == value) return type;
    }
    return switch (value) {
      'store' || 'general_commerce' => PlaceType.generalStore,
      'services' => PlaceType.otherServices,
      _ => null,
    };
  }
}

/// Parses a JSON array of type strings. Missing, null, or malformed values
/// become `[]`. Unknown entries and duplicates are dropped.
List<PlaceType> placeTypesFromJson(Object? json) {
  if (json is! List) return const [];
  final seen = <PlaceType>{};
  final result = <PlaceType>[];
  for (final item in json) {
    final type = PlaceType.tryParse(item);
    if (type == null || !seen.add(type)) continue;
    result.add(type);
  }
  return result;
}

List<String> placeTypesToJson(List<PlaceType> types) {
  final seen = <PlaceType>{};
  return [
    for (final type in types)
      if (seen.add(type)) type.wireValue,
  ];
}

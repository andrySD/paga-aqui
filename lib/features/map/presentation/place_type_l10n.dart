import 'package:paga_aqui/data/models/place/place_type.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

String placeCategoryLabel(AppLocalizations l10n, PlaceTypeCategory category) {
  return switch (category) {
    PlaceTypeCategory.food => l10n.placeCategoryFood,
    PlaceTypeCategory.shopping => l10n.placeCategoryShopping,
    PlaceTypeCategory.services => l10n.placeCategoryServices,
  };
}

String placeTypeLabel(AppLocalizations l10n, PlaceType type) {
  return switch (type) {
    PlaceType.restaurant => l10n.placeTypeRestaurant,
    PlaceType.cafe => l10n.placeTypeCafe,
    PlaceType.fastFood => l10n.placeTypeFastFood,
    PlaceType.bakery => l10n.placeTypeBakery,
    PlaceType.iceCream => l10n.placeTypeIceCream,
    PlaceType.bar => l10n.placeTypeBar,
    PlaceType.preparedFood => l10n.placeTypePreparedFood,
    PlaceType.market => l10n.placeTypeMarket,
    PlaceType.foodStore => l10n.placeTypeFoodStore,
    PlaceType.butcher => l10n.placeTypeButcher,
    PlaceType.personalCare => l10n.placeTypePersonalCare,
    PlaceType.pharmacy => l10n.placeTypePharmacy,
    PlaceType.clothing => l10n.placeTypeClothing,
    PlaceType.electronics => l10n.placeTypeElectronics,
    PlaceType.hardware => l10n.placeTypeHardware,
    PlaceType.homeGoods => l10n.placeTypeHomeGoods,
    PlaceType.generalStore => l10n.placeTypeGeneralStore,
    PlaceType.crafts => l10n.placeTypeCrafts,
    PlaceType.beauty => l10n.placeTypeBeauty,
    PlaceType.repairs => l10n.placeTypeRepairs,
    PlaceType.techServices => l10n.placeTypeTechServices,
    PlaceType.automotive => l10n.placeTypeAutomotive,
    PlaceType.laundry => l10n.placeTypeLaundry,
    PlaceType.transport => l10n.placeTypeTransport,
    PlaceType.professionalServices => l10n.placeTypeProfessionalServices,
    PlaceType.otherServices => l10n.placeTypeOtherServices,
    PlaceType.lodging => l10n.placeTypeLodging,
  };
}

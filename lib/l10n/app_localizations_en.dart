// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Paga Aquí';

  @override
  String get mapTileLoadError => 'Could not load map tiles.';

  @override
  String get retry => 'Retry';

  @override
  String get zoomInTooltip => 'Zoom in';

  @override
  String get zoomOutTooltip => 'Zoom out';

  @override
  String get mapPlacesLoadError => 'Could not load saved places.';

  @override
  String get mapPlaceSaveError => 'Could not save the place.';

  @override
  String get mapPlaceSaveSuccess => 'Place saved.';

  @override
  String get createPlaceSheetTitle => 'New place';

  @override
  String get placeTitleLabel => 'Title';

  @override
  String get placeTitleHint => 'e.g. Cafe La Habana';

  @override
  String get placeDescriptionLabel => 'Description';

  @override
  String get placeDescriptionHint => 'What they accept, hours, notes…';

  @override
  String get placeTitleRequired => 'Enter a title.';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get navMap => 'Map';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navProfile => 'Profile';
}

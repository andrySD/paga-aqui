// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Paga Aquí';

  @override
  String get mapTileLoadError => 'No se pudieron cargar los tiles del mapa.';

  @override
  String get retry => 'Reintentar';

  @override
  String get zoomInTooltip => 'Acercar';

  @override
  String get zoomOutTooltip => 'Alejar';

  @override
  String get mapPlacesLoadError =>
      'No se pudieron cargar los lugares guardados.';

  @override
  String get mapPlaceSaveError => 'No se pudo guardar el lugar.';

  @override
  String get mapPlaceSaveSuccess => 'Lugar guardado.';

  @override
  String get createPlaceSheetTitle => 'Nuevo lugar';

  @override
  String get placeTitleLabel => 'Título';

  @override
  String get placeTitleHint => 'ej. Café La Habana';

  @override
  String get placeDescriptionLabel => 'Descripción';

  @override
  String get placeDescriptionHint => 'Qué aceptan, horario, notas…';

  @override
  String get placeTitleRequired => 'Escribe un título.';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get navMap => 'Mapa';

  @override
  String get navFavorites => 'Favoritos';

  @override
  String get navProfile => 'Perfil';
}

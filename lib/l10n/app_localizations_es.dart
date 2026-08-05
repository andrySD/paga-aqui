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
  String get mapPointsLoadError =>
      'No se pudieron cargar los puntos guardados.';

  @override
  String get mapPointSaveError => 'No se pudo guardar el punto.';

  @override
  String get navMap => 'Mapa';

  @override
  String get navFavorites => 'Favoritos';

  @override
  String get navProfile => 'Perfil';
}

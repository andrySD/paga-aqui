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
  String get mapTileLoadError => 'No se pudo cargar el mapa sin conexión.';

  @override
  String get mapAndroidOnly =>
      'El mapa sin conexión está disponible solo en Android.';

  @override
  String get mapOsmAttribution => '© OpenStreetMap contributors';

  @override
  String get retry => 'Reintentar';

  @override
  String get zoomInTooltip => 'Acercar';

  @override
  String get zoomOutTooltip => 'Alejar';

  @override
  String get refreshPlacesTooltip => 'Actualizar lugares';

  @override
  String get mapPlacesLoadError =>
      'No se pudieron cargar los lugares guardados.';

  @override
  String get mapPlacesRefreshSuccess => 'Lugares actualizados.';

  @override
  String get mapPlacesRefreshError =>
      'No se pudieron actualizar los lugares. Se muestran los guardados en el dispositivo.';

  @override
  String get mapPlacesRefreshHint =>
      'Toca para actualizar los lugares desde internet.';

  @override
  String get mapPlaceSaveError => 'No se pudo guardar el lugar.';

  @override
  String get mapPlaceSaveSuccess => 'Lugar guardado.';

  @override
  String get myLocationTooltip => 'Mi ubicación';

  @override
  String get locationRationaleTitle => 'Usar tu ubicación';

  @override
  String get locationRationaleBody =>
      'Usamos tu ubicación para centrar el mapa donde estás y ayudarte a registrar un lugar cercano.';

  @override
  String get locationRationaleContinue => 'Continuar';

  @override
  String get locationPermissionDenied =>
      'Sin el permiso de ubicación no podemos mostrar tu posición.';

  @override
  String get locationPermissionPermanentlyDenied =>
      'El permiso de ubicación está desactivado. Actívalo en Ajustes para ver tu posición.';

  @override
  String get locationServicesDisabled =>
      'La ubicación del dispositivo está desactivada. Actívala para ver tu posición.';

  @override
  String get locationUnavailable =>
      'No se pudo obtener tu ubicación. Intenta de nuevo.';

  @override
  String get openSettings => 'Abrir ajustes';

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
  String get close => 'Cerrar';

  @override
  String get navMap => 'Mapa';

  @override
  String get navFavorites => 'Favoritos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get authSignInTitle => 'Iniciar sesión';

  @override
  String get authPageTitle => 'Paga Aquí';

  @override
  String get authPageSubtitle =>
      'Inicia sesión con Google para agregar lugares y guardar favoritos.';

  @override
  String get authSignInWithGoogle => 'Continuar con Google';

  @override
  String get authSignOut => 'Cerrar sesión';

  @override
  String authSignedInAs(String email) {
    return 'Sesión iniciada como $email';
  }

  @override
  String get authWelcome => 'Bienvenido';

  @override
  String get authSignInSuccess => 'Sesión iniciada.';

  @override
  String get authRequiredToAddPlace => 'Inicia sesión para agregar un lugar.';

  @override
  String get authBackTooltip => 'Atrás';

  @override
  String get favoritesSignInPrompt =>
      'Inicia sesión para guardar y ver tus favoritos.';

  @override
  String get favoritesEmpty =>
      'Aún no tienes favoritos. Guarda lugares desde el mapa.';

  @override
  String get refreshFavoritesTooltip => 'Actualizar favoritos';

  @override
  String get favoritesRefreshSuccess => 'Favoritos actualizados.';

  @override
  String get favoritesRefreshError =>
      'No se pudieron actualizar los favoritos. Se muestran los guardados en el dispositivo.';

  @override
  String get favoriteAddSuccess => 'Agregado a favoritos.';

  @override
  String get favoriteRemoveSuccess => 'Eliminado de favoritos.';

  @override
  String get favoriteToggleError => 'No se pudieron actualizar los favoritos.';

  @override
  String get favoriteTooltip => 'Agregar a favoritos';

  @override
  String get unfavoriteTooltip => 'Quitar de favoritos';

  @override
  String get profileSignInPrompt => 'Inicia sesión para gestionar tu cuenta.';

  @override
  String get profileMyPlaces => 'Mis lugares';

  @override
  String get myPlacesTitle => 'Mis lugares';

  @override
  String get myPlacesSearchHint => 'Buscar por nombre o descripción';

  @override
  String get myPlacesEmpty => 'Aún no tienes lugares. Agrégalos desde el mapa.';

  @override
  String get myPlacesLoadError => 'No se pudieron cargar tus lugares.';

  @override
  String get editPlaceSheetTitle => 'Editar lugar';

  @override
  String get placeHideConfirmTitle => '¿Eliminar este lugar?';

  @override
  String get placeHideConfirmMessage =>
      'Dejará de ser visible para los demás usuarios. Podrás seguir usando la app con normalidad.';

  @override
  String get placeHideConfirmAction => 'Eliminar';

  @override
  String get placeHideSuccess => 'Lugar eliminado.';

  @override
  String get placeHideError => 'No se pudo eliminar el lugar.';

  @override
  String get placeUpdateSuccess => 'Lugar actualizado.';

  @override
  String get placeUpdateError => 'No se pudo actualizar el lugar.';

  @override
  String get reportPlace => 'Reportar';

  @override
  String get reportPlaceTooltip => 'Reportar un problema con este lugar';

  @override
  String get placeDetailsDescriptionLabel => 'Descripción';

  @override
  String get reportConfirmTitle => '¿Reportar este lugar?';

  @override
  String get reportConfirmMessage =>
      'Cuéntanos si la información es incorrecta o el lugar ya no acepta transferencias. Enviaremos tu reporte al creador.';

  @override
  String get reportConfirmAction => 'Reportar';

  @override
  String get placeReportedIndicator =>
      'Este lugar tiene reportes de otros usuarios.';

  @override
  String get placeReportedInfoTitle => 'Este lugar tiene reportes';

  @override
  String get placeReportedInfoBody =>
      'Varios usuarios reportaron problemas con este lugar. La información podría estar desactualizada o ser incorrecta.';

  @override
  String get placeReportedInfoAction => 'Entendido';

  @override
  String get reportSuccess => 'Gracias. Recibimos tu reporte.';

  @override
  String get reportSignInRequired => 'Inicia sesión para reportar un lugar.';

  @override
  String get reportOwnPlace => 'No puedes reportar tu propio lugar.';

  @override
  String get reportAlreadyReported => 'Ya reportaste este lugar.';

  @override
  String get reportError => 'No se pudo enviar el reporte.';

  @override
  String get getDirections => 'Cómo llegar';

  @override
  String get directionsTitle => 'Cómo llegar';

  @override
  String get directionsLoading => 'Calculando ruta...';

  @override
  String get directionsError =>
      'No se pudo calcular la ruta. Intenta de nuevo.';

  @override
  String get directionsNoRoute => 'No se encontró una ruta hasta este lugar.';

  @override
  String get directionsLocationRequired =>
      'Se necesita tu ubicación para calcular la ruta.';

  @override
  String get directionsSteps => 'Indicaciones';

  @override
  String get directionsContinue => 'Continúa';

  @override
  String routeDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String routeDistanceKilometers(String kilometers) {
    return '$kilometers km';
  }

  @override
  String routeEtaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String routeEtaHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get myPlacesReportWarning =>
      'Varios usuarios reportaron problemas con este lugar.';

  @override
  String get myPlacesReportInfoTitle => 'Reportes de este lugar';

  @override
  String get myPlacesReportInfoBody =>
      'Varios usuarios reportaron problemas con este lugar. Elimínalo o verifica y actualiza la información. Si no respondes en 30 días, el lugar se eliminará automáticamente.';

  @override
  String get myPlacesReportInfoAction => 'Entendido';

  @override
  String get profileAttentionBadgeSemantics =>
      'Atención necesaria en tus lugares';

  @override
  String get errorUnknown =>
      'Ocurrió un error inesperado. Por favor, intenta de nuevo.';

  @override
  String get errorNetworkFailed =>
      'Error de conexión. Verifica tu internet e intenta de nuevo.';

  @override
  String get errorAuthPopupClose =>
      'La ventana de inicio de sesión con Google se cerró antes de completarse.';

  @override
  String get errorGoogleSignInInterrupted =>
      'El inicio de sesión con Google se interrumpió. Intenta de nuevo.';

  @override
  String get errorGoogleSignInClientConfigurationError =>
      'La configuración del inicio de sesión con Google no es válida.';

  @override
  String get errorGoogleSignInProviderConfigurationError =>
      'El inicio de sesión con Google no está disponible.';

  @override
  String get errorGoogleSignInUiUnavailable =>
      'No se pudo mostrar la pantalla de inicio de sesión con Google.';

  @override
  String get errorUserMismatch =>
      'Esta cuenta de Google no coincide con el usuario esperado.';

  @override
  String get errorOverRequestRateLimit =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get errorSessionExpired =>
      'Tu sesión expiró o necesita internet. Inicia sesión de nuevo para continuar.';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingGetStarted => 'Empezar';

  @override
  String get onboardingPage1Title => 'Encuentra dónde pagar';

  @override
  String get onboardingPage1Subtitle =>
      'Los lugares que aceptan transferencia están en el mapa.';

  @override
  String get onboardingPage2Title => 'Un mapa colaborativo';

  @override
  String get onboardingPage2Subtitle =>
      'Cualquiera puede ver los lugares y registrar otros nuevos.';

  @override
  String get onboardingPage3Title => 'Toca el mapa para registrar';

  @override
  String get onboardingPage3Subtitle => 'Añade un lugar nuevo con un toque.';

  @override
  String get onboardingPage4Title => 'Explora y guarda favoritos';

  @override
  String get onboardingPage4Subtitle =>
      'Navega cientos de lugares y marca los que te importan.';
}

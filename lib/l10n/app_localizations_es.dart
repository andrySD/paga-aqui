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

  @override
  String get authSignInTitle => 'Iniciar sesión';

  @override
  String get authSignUpTitle => 'Crear cuenta';

  @override
  String get authEmailLabel => 'Correo';

  @override
  String get authEmailHint => 'tu@ejemplo.com';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authPasswordHint => 'Al menos 6 caracteres';

  @override
  String get authEmailRequired => 'Escribe tu correo.';

  @override
  String get authEmailInvalid => 'Escribe un correo válido.';

  @override
  String get authPasswordRequired => 'Escribe tu contraseña.';

  @override
  String get authPasswordTooShort => 'Usa al menos 6 caracteres.';

  @override
  String get authSignInWithGoogle => 'Continuar con Google';

  @override
  String get authSignInWithEmail => 'Entrar con correo';

  @override
  String get authSignUpWithEmail => 'Crear cuenta';

  @override
  String get authOrDivider => 'o';

  @override
  String get authSwitchToSignUp => '¿No tienes cuenta? Regístrate';

  @override
  String get authSwitchToSignIn => '¿Ya tienes cuenta? Inicia sesión';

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
  String get authSignUpSuccess => 'Cuenta creada.';

  @override
  String get authRequiredToAddPlace => 'Inicia sesión para agregar un lugar.';

  @override
  String get authBackTooltip => 'Atrás';

  @override
  String get favoritesSignInPrompt =>
      'Inicia sesión para guardar y ver tus favoritos.';

  @override
  String get profileSignInPrompt => 'Inicia sesión para gestionar tu cuenta.';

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
  String get errorInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get errorEmailExists => 'Ya existe una cuenta con este correo.';

  @override
  String get errorWeakPassword => 'Elige una contraseña más segura.';

  @override
  String get errorOverRequestRateLimit =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get errorSessionExpired =>
      'Tu sesión expiró o necesita internet. Inicia sesión de nuevo para continuar.';
}

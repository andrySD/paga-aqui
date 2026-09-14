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
  String get placeTypesLabel => 'Categoría';

  @override
  String get placeTypesSubtitle => 'Opcional. Ayuda a encontrar este lugar.';

  @override
  String get placeTypesSelect => 'Seleccionar categorías';

  @override
  String get placeTypesEdit => 'Editar categorías';

  @override
  String get placeTypesPickerTitle => 'Categoría';

  @override
  String get placeTypesPickerSubtitle => 'Puedes marcar más de una.';

  @override
  String get placeTypesPickerDone => 'Listo';

  @override
  String placeTypeRemoveSemantics(String type) {
    return 'Quitar $type';
  }

  @override
  String get placeCategoryFood => '🍽️ Comida';

  @override
  String get placeCategoryShopping => '🛒 Compras';

  @override
  String get placeCategoryServices => '🛠️ Servicios';

  @override
  String get placeTypeRestaurant => 'Restaurante';

  @override
  String get placeTypeCafe => 'Cafetería';

  @override
  String get placeTypeFastFood => 'Comida rápida';

  @override
  String get placeTypeBakery => 'Panadería y dulcería';

  @override
  String get placeTypeIceCream => 'Heladería';

  @override
  String get placeTypeBar => 'Bar';

  @override
  String get placeTypePreparedFood => 'Comida preparada';

  @override
  String get placeTypeMarket => 'Mercado';

  @override
  String get placeTypeFoodStore => 'Tienda de alimentos';

  @override
  String get placeTypeButcher => 'Carnicería';

  @override
  String get placeTypePersonalCare => 'Aseo y cuidado personal';

  @override
  String get placeTypePharmacy => 'Farmacia';

  @override
  String get placeTypeClothing => 'Ropa y calzado';

  @override
  String get placeTypeElectronics => 'Electrónica';

  @override
  String get placeTypeHardware => 'Ferretería';

  @override
  String get placeTypeHomeGoods => 'Hogar';

  @override
  String get placeTypeGeneralStore => 'Tienda general';

  @override
  String get placeTypeCrafts => 'Artesanía';

  @override
  String get placeTypeBeauty => 'Belleza';

  @override
  String get placeTypeRepairs => 'Reparaciones';

  @override
  String get placeTypeTechServices => 'Servicios tecnológicos';

  @override
  String get placeTypeAutomotive => 'Automotriz';

  @override
  String get placeTypeLaundry => 'Lavandería';

  @override
  String get placeTypeTransport => 'Transporte';

  @override
  String get placeTypeProfessionalServices => 'Servicios profesionales';

  @override
  String get placeTypeOtherServices => 'Otros servicios';

  @override
  String get placeTypeLodging => 'Alojamiento';

  @override
  String get mapTypeFilterTooltip => 'Filtrar lugares por categoría';

  @override
  String get mapTypeFilterClear => 'Borrar selección';

  @override
  String get mapTypeFilterActiveSemantics => 'Filtro de categoría activo';

  @override
  String get mapTypeFilterSheetTitle => 'Filtrar mapa';

  @override
  String get mapTypeFilterSheetSubtitle =>
      'Elige una o más categorías. Toca de nuevo para quitar una.';

  @override
  String get mapSearchHint => 'Buscar lugares';

  @override
  String get mapSearchNoResults => 'No se encontraron lugares';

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
  String get authSignOutConfirmTitle => '¿Cerrar sesión?';

  @override
  String get authSignOutConfirmMessage =>
      'Tu sesión terminará. Volverás a la experiencia sin sesión y tendrás que iniciar sesión de nuevo para agregar lugares o gestionar tu cuenta.';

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
  String get profileContact => 'Contáctenos';

  @override
  String get profileContactEmail => 'Correo';

  @override
  String get profileContactTelegram => 'Telegram';

  @override
  String get profileContactWhatsApp => 'WhatsApp';

  @override
  String get profileContactFacebook => 'Facebook';

  @override
  String get profileContactLaunchError =>
      'No se pudo abrir el enlace. Comprueba que tengas la app o el navegador disponible.';

  @override
  String get contactMessageWriteToUs => 'Escríbenos';

  @override
  String get contactMessageSheetTitle => 'Escríbenos';

  @override
  String get contactMessageFollowUpHint =>
      'Deja un teléfono o correo para escribirte y ayudarte.';

  @override
  String get contactMessageLabel => 'Mensaje';

  @override
  String get contactMessageHint =>
      'Describe un problema, una sugerencia o una opinión';

  @override
  String get contactMessagePhoneLabel => 'Teléfono (Opcional)';

  @override
  String get contactMessagePhoneHint => '00000000';

  @override
  String get contactMessageEmailLabel => 'Correo (Opcional)';

  @override
  String get contactMessageEmailHint => 'correo@ejemplo.com';

  @override
  String get contactMessageEmailInvalid => 'Escribe un correo válido.';

  @override
  String get contactMessagePhoneInvalid => 'Escribe un teléfono válido.';

  @override
  String get contactMessageSubmit => 'Enviar';

  @override
  String get contactMessageSuccess =>
      'Mensaje enviado. Gracias por escribirnos.';

  @override
  String get profileChangeLanguage => 'Cambiar a inglés';

  @override
  String get profileChangeToLight => 'Cambiar a claro';

  @override
  String get profileChangeToDark => 'Cambiar a oscuro';

  @override
  String get profileDeleteAccount => 'Eliminar cuenta';

  @override
  String get profileDeleteAccountConfirmTitle => '¿Eliminar cuenta?';

  @override
  String get profileDeleteAccountConfirmMessage =>
      'Esto elimina tu cuenta de forma permanente y cierra la sesión. Ya no serás dueño ni podrás gestionar tus lugares.\n\nPor defecto, tus lugares siguen en el mapa. Sin un dueño, si acumulan reportes, otros usuarios podrían dejar de verlos más adelante (tras 30 días de gracia).';

  @override
  String get profileDeleteAccountAlsoRemovePlaces =>
      'También eliminar mis lugares del mapa';

  @override
  String get profileDeleteAccountConfirmAction => 'Eliminar cuenta';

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
  String get placeShareTooltip => 'Compartir este lugar';

  @override
  String get placeShareAttribution => 'Compartido desde la app Paga Aquí';

  @override
  String get placeShareError => 'No se pudo compartir el lugar.';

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
      'Los reportes sugieren que esta informacion puede estar desactualizada o que este lugar ya no acepta transferencias.';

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
  String get errorContentBlockedTitle => 'Título no permitido.';

  @override
  String get errorContentBlockedDescription => 'Descripción no permitida.';

  @override
  String get errorUserBanned =>
      'Tu usuario ha sido baneado de nuestra plataforma.';

  @override
  String get placeTitleTooLong =>
      'El título es demasiado largo (máx. 80 caracteres).';

  @override
  String get placeDescriptionTooLong =>
      'La descripción es demasiado larga (máx. 500 caracteres).';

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
  String get errorDeleteAccountPlacesHidden =>
      'Tus lugares se eliminaron del mapa, pero no se pudo borrar la cuenta. Inténtalo de nuevo.';

  @override
  String get errorLicenseUnpaid => 'Aún no se activa la licencia.';

  @override
  String get errorLicenseNeedsApklisAuth =>
      'Inicia sesión en Apklis y vuelve a intentarlo.';

  @override
  String get errorLicenseUnpublished =>
      'La licencia todavía no está disponible.';

  @override
  String get errorLicensePurchaseTimeout => 'El pago tardó demasiado.';

  @override
  String get errorLicensePluginError => 'No se pudo comprobar la licencia.';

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

  @override
  String get licenseTitle => 'Licencia';

  @override
  String get licenseChecking => 'Comprobando tu licencia…';

  @override
  String get licenseVerificationTitle => 'Activa Paga Aquí';

  @override
  String get licenseVerificationSubtitle =>
      'Tu compra desbloquea la app y ayuda a mantener y mejorar un mapa útil para toda la comunidad.';

  @override
  String get licensePurchase => 'Comprar licencia';

  @override
  String get licensePurchaseSuccess => 'Licencia comprada correctamente.';

  @override
  String get licenseRetry => '¿Ya compraste? Verificar licencia';

  @override
  String get licenseOpenApklis => 'Abrir Apklis';

  @override
  String get licensePaymentGuideLink =>
      '¿Problemas para pagar? Ver la guía paso a paso';

  @override
  String get licensePaymentGuideLaunchError =>
      'No se pudo abrir el enlace. Comprueba que tengas la app o el navegador disponible.';

  @override
  String get licenseContactHelpLabel => '¿Necesitas ayuda?';

  @override
  String get licenseUnpaidTitle => 'Se requiere licencia';

  @override
  String get licenseUnpaidBody =>
      'Necesitas Apklis instalada y una sesión iniciada.';

  @override
  String get licenseNeedsAuthTitle => 'Inicia sesión en Apklis';

  @override
  String get licenseNeedsAuthBody => 'Abre Apklis, entra y vuelve a comprobar.';

  @override
  String get licenseUnpublishedTitle => 'Licencias no publicadas';

  @override
  String get licenseUnpublishedBody =>
      'El grupo de licencias aún no está publicado en la consola de Apklis. Inténtalo más tarde.';

  @override
  String get licensePluginErrorTitle => 'No se pudo verificar';

  @override
  String get licensePluginErrorBody =>
      'Revisa la conexión y que Apklis esté instalada.';

  @override
  String get licensePurchaseTimeoutBody =>
      'El pago tardó demasiado. Inténtalo de nuevo.';

  @override
  String get licenseTipsHelpLink =>
      '¿Problemas para pagar o activar? Ver consejos';

  @override
  String get licenseTipsGotIt => 'Entendido';

  @override
  String get licenseTipsTitle =>
      '¿La verificación falla? Transfermóvil puede demorar en avisar a Apklis.';

  @override
  String get licenseTipsWhy => 'Algunos consejos útiles:';

  @override
  String get licenseTipKeepApklisOpen =>
      'Mantén Apklis abierta en segundo plano con la cuenta que hizo la compra.';

  @override
  String get licenseTipRelogin =>
      'Si aún no aparece como activa, cierra sesión en Apklis y vuelve a entrar.';

  @override
  String get licenseTipWaitHour =>
      'La activación puede tardar un poco en completarse. Espera una hora y vuelve a intentarlo.';

  @override
  String get licenseHeroSemantics => 'Licencia';

  @override
  String get maintenanceTitle => 'Estamos en mantenimiento';

  @override
  String get maintenanceBody =>
      'Estamos haciendo correcciones en Paga Aquí. Por ahora la app no está disponible.';

  @override
  String get maintenanceAnimationSemantics => 'Mantenimiento';

  @override
  String get connectionErrorTitle => 'Sin conexión';

  @override
  String get connectionErrorAnimationSemantics => 'Sin conexión a internet';

  @override
  String get accessVerificationErrorTitle => 'No pudimos verificar tu acceso';

  @override
  String get accessVerificationErrorSubtitle =>
      'Ocurrió un problema al confirmar este dispositivo. Inténtalo de nuevo para continuar.';

  @override
  String get accessVerificationErrorAnimationSemantics =>
      'Acceso no verificado';

  @override
  String get trialIntroEyebrow => 'PRUEBA DE 3 DÍAS';

  @override
  String get trialIntroTitle => 'Explora Paga Aquí sin límites';

  @override
  String get trialIntroBody =>
      'Activa 72 horas de acceso completo al mapa para ver lugares en los que pagar por transferencia en todo el país.';

  @override
  String get trialIntroDurationTitle => '72 horas';

  @override
  String get trialIntroDurationBody => 'Desde que la actives';

  @override
  String get trialIntroAccessTitle => 'Mapa completo';

  @override
  String get trialIntroOnlineNote =>
      'Se necesita conexión para validar el período de prueba.';

  @override
  String get trialStart => 'Iniciar prueba';

  @override
  String get trialIntroHeroSemantics => 'Tres días de prueba';

  @override
  String get trialModeLabel => 'Período de prueba';

  @override
  String trialDaysRemaining(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días restantes',
      one: '1 día restante',
    );
    return '$_temp0';
  }

  @override
  String get trialBuy => 'Comprar';

  @override
  String get upgradeDialogTitle => 'Actualiza Paga Aquí';

  @override
  String upgradeDialogBody(
    String appName,
    String storeVersion,
    String installedVersion,
  ) {
    return 'Hay una nueva versión de $appName. Versión $storeVersion disponible (tienes $installedVersion).';
  }

  @override
  String get upgradeDialogPrompt => '¿Quieres actualizar ahora?';

  @override
  String get upgradeDialogReleaseNotes => 'Novedades';

  @override
  String get upgradeDialogIgnore => 'Ignorar';

  @override
  String get upgradeDialogLater => 'Más tarde';

  @override
  String get upgradeDialogUpdate => 'Actualizar';
}

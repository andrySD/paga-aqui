import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Paga Aquí'**
  String get appTitle;

  /// No description provided for @mapTileLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el mapa sin conexión.'**
  String get mapTileLoadError;

  /// No description provided for @mapAndroidOnly.
  ///
  /// In es, this message translates to:
  /// **'El mapa sin conexión está disponible solo en Android.'**
  String get mapAndroidOnly;

  /// No description provided for @mapOsmAttribution.
  ///
  /// In es, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get mapOsmAttribution;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @zoomInTooltip.
  ///
  /// In es, this message translates to:
  /// **'Acercar'**
  String get zoomInTooltip;

  /// No description provided for @zoomOutTooltip.
  ///
  /// In es, this message translates to:
  /// **'Alejar'**
  String get zoomOutTooltip;

  /// No description provided for @refreshPlacesTooltip.
  ///
  /// In es, this message translates to:
  /// **'Actualizar lugares'**
  String get refreshPlacesTooltip;

  /// No description provided for @mapPlacesLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los lugares guardados.'**
  String get mapPlacesLoadError;

  /// No description provided for @mapPlacesRefreshSuccess.
  ///
  /// In es, this message translates to:
  /// **'Lugares actualizados.'**
  String get mapPlacesRefreshSuccess;

  /// No description provided for @mapPlacesRefreshError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron actualizar los lugares. Se muestran los guardados en el dispositivo.'**
  String get mapPlacesRefreshError;

  /// No description provided for @mapPlacesRefreshHint.
  ///
  /// In es, this message translates to:
  /// **'Toca para actualizar los lugares desde internet.'**
  String get mapPlacesRefreshHint;

  /// No description provided for @mapPlaceSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el lugar.'**
  String get mapPlaceSaveError;

  /// No description provided for @mapPlaceSaveSuccess.
  ///
  /// In es, this message translates to:
  /// **'Lugar guardado.'**
  String get mapPlaceSaveSuccess;

  /// No description provided for @myLocationTooltip.
  ///
  /// In es, this message translates to:
  /// **'Mi ubicación'**
  String get myLocationTooltip;

  /// No description provided for @locationRationaleTitle.
  ///
  /// In es, this message translates to:
  /// **'Usar tu ubicación'**
  String get locationRationaleTitle;

  /// No description provided for @locationRationaleBody.
  ///
  /// In es, this message translates to:
  /// **'Usamos tu ubicación para centrar el mapa donde estás y ayudarte a registrar un lugar cercano.'**
  String get locationRationaleBody;

  /// No description provided for @locationRationaleContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get locationRationaleContinue;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Sin el permiso de ubicación no podemos mostrar tu posición.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionPermanentlyDenied.
  ///
  /// In es, this message translates to:
  /// **'El permiso de ubicación está desactivado. Actívalo en Ajustes para ver tu posición.'**
  String get locationPermissionPermanentlyDenied;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In es, this message translates to:
  /// **'La ubicación del dispositivo está desactivada. Actívala para ver tu posición.'**
  String get locationServicesDisabled;

  /// No description provided for @locationUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo obtener tu ubicación. Intenta de nuevo.'**
  String get locationUnavailable;

  /// No description provided for @openSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get openSettings;

  /// No description provided for @createPlaceSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo lugar'**
  String get createPlaceSheetTitle;

  /// No description provided for @placeTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get placeTitleLabel;

  /// No description provided for @placeTitleHint.
  ///
  /// In es, this message translates to:
  /// **'ej. Café La Habana'**
  String get placeTitleHint;

  /// No description provided for @placeDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get placeDescriptionLabel;

  /// No description provided for @placeDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Qué aceptan, horario, notas…'**
  String get placeDescriptionHint;

  /// No description provided for @placeTitleRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un título.'**
  String get placeTitleRequired;

  /// No description provided for @placeTypesLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get placeTypesLabel;

  /// No description provided for @placeTypesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Ayuda a encontrar este lugar.'**
  String get placeTypesSubtitle;

  /// No description provided for @placeTypesSelect.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar categorías'**
  String get placeTypesSelect;

  /// No description provided for @placeTypesEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar categorías'**
  String get placeTypesEdit;

  /// No description provided for @placeTypesPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get placeTypesPickerTitle;

  /// No description provided for @placeTypesPickerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Puedes marcar más de una.'**
  String get placeTypesPickerSubtitle;

  /// No description provided for @placeTypesPickerDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get placeTypesPickerDone;

  /// No description provided for @placeTypeRemoveSemantics.
  ///
  /// In es, this message translates to:
  /// **'Quitar {type}'**
  String placeTypeRemoveSemantics(String type);

  /// No description provided for @placeCategoryFood.
  ///
  /// In es, this message translates to:
  /// **'🍽️ Comida'**
  String get placeCategoryFood;

  /// No description provided for @placeCategoryShopping.
  ///
  /// In es, this message translates to:
  /// **'🛒 Compras'**
  String get placeCategoryShopping;

  /// No description provided for @placeCategoryServices.
  ///
  /// In es, this message translates to:
  /// **'🛠️ Servicios'**
  String get placeCategoryServices;

  /// No description provided for @placeTypeRestaurant.
  ///
  /// In es, this message translates to:
  /// **'Restaurante'**
  String get placeTypeRestaurant;

  /// No description provided for @placeTypeCafe.
  ///
  /// In es, this message translates to:
  /// **'Cafetería'**
  String get placeTypeCafe;

  /// No description provided for @placeTypeFastFood.
  ///
  /// In es, this message translates to:
  /// **'Comida rápida'**
  String get placeTypeFastFood;

  /// No description provided for @placeTypeBakery.
  ///
  /// In es, this message translates to:
  /// **'Panadería y dulcería'**
  String get placeTypeBakery;

  /// No description provided for @placeTypeIceCream.
  ///
  /// In es, this message translates to:
  /// **'Heladería'**
  String get placeTypeIceCream;

  /// No description provided for @placeTypeBar.
  ///
  /// In es, this message translates to:
  /// **'Bar'**
  String get placeTypeBar;

  /// No description provided for @placeTypePreparedFood.
  ///
  /// In es, this message translates to:
  /// **'Comida preparada'**
  String get placeTypePreparedFood;

  /// No description provided for @placeTypeMarket.
  ///
  /// In es, this message translates to:
  /// **'Mercado'**
  String get placeTypeMarket;

  /// No description provided for @placeTypeFoodStore.
  ///
  /// In es, this message translates to:
  /// **'Tienda de alimentos'**
  String get placeTypeFoodStore;

  /// No description provided for @placeTypeButcher.
  ///
  /// In es, this message translates to:
  /// **'Carnicería'**
  String get placeTypeButcher;

  /// No description provided for @placeTypePersonalCare.
  ///
  /// In es, this message translates to:
  /// **'Aseo y cuidado personal'**
  String get placeTypePersonalCare;

  /// No description provided for @placeTypePharmacy.
  ///
  /// In es, this message translates to:
  /// **'Farmacia'**
  String get placeTypePharmacy;

  /// No description provided for @placeTypeClothing.
  ///
  /// In es, this message translates to:
  /// **'Ropa y calzado'**
  String get placeTypeClothing;

  /// No description provided for @placeTypeElectronics.
  ///
  /// In es, this message translates to:
  /// **'Electrónica'**
  String get placeTypeElectronics;

  /// No description provided for @placeTypeHardware.
  ///
  /// In es, this message translates to:
  /// **'Ferretería'**
  String get placeTypeHardware;

  /// No description provided for @placeTypeHomeGoods.
  ///
  /// In es, this message translates to:
  /// **'Hogar'**
  String get placeTypeHomeGoods;

  /// No description provided for @placeTypeGeneralStore.
  ///
  /// In es, this message translates to:
  /// **'Tienda general'**
  String get placeTypeGeneralStore;

  /// No description provided for @placeTypeCrafts.
  ///
  /// In es, this message translates to:
  /// **'Artesanía'**
  String get placeTypeCrafts;

  /// No description provided for @placeTypeBeauty.
  ///
  /// In es, this message translates to:
  /// **'Belleza'**
  String get placeTypeBeauty;

  /// No description provided for @placeTypeRepairs.
  ///
  /// In es, this message translates to:
  /// **'Reparaciones'**
  String get placeTypeRepairs;

  /// No description provided for @placeTypeTechServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios tecnológicos'**
  String get placeTypeTechServices;

  /// No description provided for @placeTypeAutomotive.
  ///
  /// In es, this message translates to:
  /// **'Automotriz'**
  String get placeTypeAutomotive;

  /// No description provided for @placeTypeLaundry.
  ///
  /// In es, this message translates to:
  /// **'Lavandería'**
  String get placeTypeLaundry;

  /// No description provided for @placeTypeTransport.
  ///
  /// In es, this message translates to:
  /// **'Transporte'**
  String get placeTypeTransport;

  /// No description provided for @placeTypeProfessionalServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios profesionales'**
  String get placeTypeProfessionalServices;

  /// No description provided for @placeTypeOtherServices.
  ///
  /// In es, this message translates to:
  /// **'Otros servicios'**
  String get placeTypeOtherServices;

  /// No description provided for @placeTypeLodging.
  ///
  /// In es, this message translates to:
  /// **'Alojamiento'**
  String get placeTypeLodging;

  /// No description provided for @mapTypeFilterTooltip.
  ///
  /// In es, this message translates to:
  /// **'Filtrar lugares por categoría'**
  String get mapTypeFilterTooltip;

  /// No description provided for @mapTypeFilterClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar selección'**
  String get mapTypeFilterClear;

  /// No description provided for @mapTypeFilterActiveSemantics.
  ///
  /// In es, this message translates to:
  /// **'Filtro de categoría activo'**
  String get mapTypeFilterActiveSemantics;

  /// No description provided for @mapTypeFilterSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Filtrar mapa'**
  String get mapTypeFilterSheetTitle;

  /// No description provided for @mapTypeFilterSheetSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige una o más categorías. Toca de nuevo para quitar una.'**
  String get mapTypeFilterSheetSubtitle;

  /// No description provided for @mapSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar lugares'**
  String get mapSearchHint;

  /// No description provided for @mapSearchNoResults.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron lugares'**
  String get mapSearchNoResults;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @navMap.
  ///
  /// In es, this message translates to:
  /// **'Mapa'**
  String get navMap;

  /// No description provided for @navFavorites.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get navFavorites;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @authSignInTitle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get authSignInTitle;

  /// No description provided for @authPageTitle.
  ///
  /// In es, this message translates to:
  /// **'Paga Aquí'**
  String get authPageTitle;

  /// No description provided for @authPageSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión con Google para agregar lugares y guardar favoritos.'**
  String get authPageSubtitle;

  /// No description provided for @authSignInWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get authSignInWithGoogle;

  /// No description provided for @authSignOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get authSignOut;

  /// No description provided for @authSignOutConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar sesión?'**
  String get authSignOutConfirmTitle;

  /// No description provided for @authSignOutConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión terminará. Volverás a la experiencia sin sesión y tendrás que iniciar sesión de nuevo para agregar lugares o gestionar tu cuenta.'**
  String get authSignOutConfirmMessage;

  /// No description provided for @authSignedInAs.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada como {email}'**
  String authSignedInAs(String email);

  /// No description provided for @authWelcome.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido'**
  String get authWelcome;

  /// No description provided for @authSignInSuccess.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada.'**
  String get authSignInSuccess;

  /// No description provided for @authRequiredToAddPlace.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para agregar un lugar.'**
  String get authRequiredToAddPlace;

  /// No description provided for @authBackTooltip.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get authBackTooltip;

  /// No description provided for @favoritesSignInPrompt.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para guardar y ver tus favoritos.'**
  String get favoritesSignInPrompt;

  /// No description provided for @favoritesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritos. Guarda lugares desde el mapa.'**
  String get favoritesEmpty;

  /// No description provided for @refreshFavoritesTooltip.
  ///
  /// In es, this message translates to:
  /// **'Actualizar favoritos'**
  String get refreshFavoritesTooltip;

  /// No description provided for @favoritesRefreshSuccess.
  ///
  /// In es, this message translates to:
  /// **'Favoritos actualizados.'**
  String get favoritesRefreshSuccess;

  /// No description provided for @favoritesRefreshError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron actualizar los favoritos. Se muestran los guardados en el dispositivo.'**
  String get favoritesRefreshError;

  /// No description provided for @favoriteAddSuccess.
  ///
  /// In es, this message translates to:
  /// **'Agregado a favoritos.'**
  String get favoriteAddSuccess;

  /// No description provided for @favoriteRemoveSuccess.
  ///
  /// In es, this message translates to:
  /// **'Eliminado de favoritos.'**
  String get favoriteRemoveSuccess;

  /// No description provided for @favoriteToggleError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron actualizar los favoritos.'**
  String get favoriteToggleError;

  /// No description provided for @favoriteTooltip.
  ///
  /// In es, this message translates to:
  /// **'Agregar a favoritos'**
  String get favoriteTooltip;

  /// No description provided for @unfavoriteTooltip.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get unfavoriteTooltip;

  /// No description provided for @profileSignInPrompt.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para gestionar tu cuenta.'**
  String get profileSignInPrompt;

  /// No description provided for @profileMyPlaces.
  ///
  /// In es, this message translates to:
  /// **'Mis lugares'**
  String get profileMyPlaces;

  /// No description provided for @profileContact.
  ///
  /// In es, this message translates to:
  /// **'Contáctenos'**
  String get profileContact;

  /// No description provided for @profileContactEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get profileContactEmail;

  /// No description provided for @profileContactTelegram.
  ///
  /// In es, this message translates to:
  /// **'Telegram'**
  String get profileContactTelegram;

  /// No description provided for @profileContactWhatsApp.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp'**
  String get profileContactWhatsApp;

  /// No description provided for @profileContactFacebook.
  ///
  /// In es, this message translates to:
  /// **'Facebook'**
  String get profileContactFacebook;

  /// No description provided for @profileContactLaunchError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el enlace. Comprueba que tengas la app o el navegador disponible.'**
  String get profileContactLaunchError;

  /// No description provided for @contactMessageWriteToUs.
  ///
  /// In es, this message translates to:
  /// **'Escríbenos'**
  String get contactMessageWriteToUs;

  /// No description provided for @contactMessageSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Escríbenos'**
  String get contactMessageSheetTitle;

  /// No description provided for @contactMessageFollowUpHint.
  ///
  /// In es, this message translates to:
  /// **'Deja un teléfono o correo para escribirte y ayudarte.'**
  String get contactMessageFollowUpHint;

  /// No description provided for @contactMessageLabel.
  ///
  /// In es, this message translates to:
  /// **'Mensaje'**
  String get contactMessageLabel;

  /// No description provided for @contactMessageHint.
  ///
  /// In es, this message translates to:
  /// **'Describe un problema, una sugerencia o una opinión'**
  String get contactMessageHint;

  /// No description provided for @contactMessagePhoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Teléfono (Opcional)'**
  String get contactMessagePhoneLabel;

  /// No description provided for @contactMessagePhoneHint.
  ///
  /// In es, this message translates to:
  /// **'00000000'**
  String get contactMessagePhoneHint;

  /// No description provided for @contactMessageEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo (Opcional)'**
  String get contactMessageEmailLabel;

  /// No description provided for @contactMessageEmailHint.
  ///
  /// In es, this message translates to:
  /// **'correo@ejemplo.com'**
  String get contactMessageEmailHint;

  /// No description provided for @contactMessageEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo válido.'**
  String get contactMessageEmailInvalid;

  /// No description provided for @contactMessagePhoneInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un teléfono válido.'**
  String get contactMessagePhoneInvalid;

  /// No description provided for @contactMessageSubmit.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get contactMessageSubmit;

  /// No description provided for @contactMessageSuccess.
  ///
  /// In es, this message translates to:
  /// **'Mensaje enviado. Gracias por escribirnos.'**
  String get contactMessageSuccess;

  /// No description provided for @profileChangeLanguage.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a inglés'**
  String get profileChangeLanguage;

  /// No description provided for @profileChangeToLight.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a claro'**
  String get profileChangeToLight;

  /// No description provided for @profileChangeToDark.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a oscuro'**
  String get profileChangeToDark;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar cuenta?'**
  String get profileDeleteAccountConfirmTitle;

  /// No description provided for @profileDeleteAccountConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Esto elimina tu cuenta de forma permanente y cierra la sesión. Ya no serás dueño ni podrás gestionar tus lugares.\n\nPor defecto, tus lugares siguen en el mapa. Sin un dueño, si acumulan reportes, otros usuarios podrían dejar de verlos más adelante (tras 30 días de gracia).'**
  String get profileDeleteAccountConfirmMessage;

  /// No description provided for @profileDeleteAccountAlsoRemovePlaces.
  ///
  /// In es, this message translates to:
  /// **'También eliminar mis lugares del mapa'**
  String get profileDeleteAccountAlsoRemovePlaces;

  /// No description provided for @profileDeleteAccountConfirmAction.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get profileDeleteAccountConfirmAction;

  /// No description provided for @myPlacesTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis lugares'**
  String get myPlacesTitle;

  /// No description provided for @myPlacesSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o descripción'**
  String get myPlacesSearchHint;

  /// No description provided for @myPlacesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes lugares. Agrégalos desde el mapa.'**
  String get myPlacesEmpty;

  /// No description provided for @myPlacesLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar tus lugares.'**
  String get myPlacesLoadError;

  /// No description provided for @editPlaceSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar lugar'**
  String get editPlaceSheetTitle;

  /// No description provided for @placeHideConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este lugar?'**
  String get placeHideConfirmTitle;

  /// No description provided for @placeHideConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Dejará de ser visible para los demás usuarios. Podrás seguir usando la app con normalidad.'**
  String get placeHideConfirmMessage;

  /// No description provided for @placeHideConfirmAction.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get placeHideConfirmAction;

  /// No description provided for @placeHideSuccess.
  ///
  /// In es, this message translates to:
  /// **'Lugar eliminado.'**
  String get placeHideSuccess;

  /// No description provided for @placeHideError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar el lugar.'**
  String get placeHideError;

  /// No description provided for @placeUpdateSuccess.
  ///
  /// In es, this message translates to:
  /// **'Lugar actualizado.'**
  String get placeUpdateSuccess;

  /// No description provided for @placeUpdateError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el lugar.'**
  String get placeUpdateError;

  /// No description provided for @reportPlace.
  ///
  /// In es, this message translates to:
  /// **'Reportar'**
  String get reportPlace;

  /// No description provided for @reportPlaceTooltip.
  ///
  /// In es, this message translates to:
  /// **'Reportar un problema con este lugar'**
  String get reportPlaceTooltip;

  /// No description provided for @placeShareTooltip.
  ///
  /// In es, this message translates to:
  /// **'Compartir este lugar'**
  String get placeShareTooltip;

  /// No description provided for @placeShareAttribution.
  ///
  /// In es, this message translates to:
  /// **'Compartido desde la app Paga Aquí'**
  String get placeShareAttribution;

  /// No description provided for @placeShareError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo compartir el lugar.'**
  String get placeShareError;

  /// No description provided for @placeDetailsDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get placeDetailsDescriptionLabel;

  /// No description provided for @reportConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Reportar este lugar?'**
  String get reportConfirmTitle;

  /// No description provided for @reportConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos si la información es incorrecta o el lugar ya no acepta transferencias. Enviaremos tu reporte al creador.'**
  String get reportConfirmMessage;

  /// No description provided for @reportConfirmAction.
  ///
  /// In es, this message translates to:
  /// **'Reportar'**
  String get reportConfirmAction;

  /// No description provided for @placeReportedIndicator.
  ///
  /// In es, this message translates to:
  /// **'Los reportes sugieren que esta informacion puede estar desactualizada o que este lugar ya no acepta transferencias.'**
  String get placeReportedIndicator;

  /// No description provided for @placeReportedInfoTitle.
  ///
  /// In es, this message translates to:
  /// **'Este lugar tiene reportes'**
  String get placeReportedInfoTitle;

  /// No description provided for @placeReportedInfoBody.
  ///
  /// In es, this message translates to:
  /// **'Varios usuarios reportaron problemas con este lugar. La información podría estar desactualizada o ser incorrecta.'**
  String get placeReportedInfoBody;

  /// No description provided for @placeReportedInfoAction.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get placeReportedInfoAction;

  /// No description provided for @reportSuccess.
  ///
  /// In es, this message translates to:
  /// **'Gracias. Recibimos tu reporte.'**
  String get reportSuccess;

  /// No description provided for @reportSignInRequired.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para reportar un lugar.'**
  String get reportSignInRequired;

  /// No description provided for @reportOwnPlace.
  ///
  /// In es, this message translates to:
  /// **'No puedes reportar tu propio lugar.'**
  String get reportOwnPlace;

  /// No description provided for @reportAlreadyReported.
  ///
  /// In es, this message translates to:
  /// **'Ya reportaste este lugar.'**
  String get reportAlreadyReported;

  /// No description provided for @reportError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar el reporte.'**
  String get reportError;

  /// No description provided for @myPlacesReportWarning.
  ///
  /// In es, this message translates to:
  /// **'Varios usuarios reportaron problemas con este lugar.'**
  String get myPlacesReportWarning;

  /// No description provided for @myPlacesReportInfoTitle.
  ///
  /// In es, this message translates to:
  /// **'Reportes de este lugar'**
  String get myPlacesReportInfoTitle;

  /// No description provided for @myPlacesReportInfoBody.
  ///
  /// In es, this message translates to:
  /// **'Varios usuarios reportaron problemas con este lugar. Elimínalo o verifica y actualiza la información. Si no respondes en 30 días, el lugar se eliminará automáticamente.'**
  String get myPlacesReportInfoBody;

  /// No description provided for @myPlacesReportInfoAction.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get myPlacesReportInfoAction;

  /// No description provided for @profileAttentionBadgeSemantics.
  ///
  /// In es, this message translates to:
  /// **'Atención necesaria en tus lugares'**
  String get profileAttentionBadgeSemantics;

  /// No description provided for @errorUnknown.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado. Por favor, intenta de nuevo.'**
  String get errorUnknown;

  /// No description provided for @errorContentBlockedTitle.
  ///
  /// In es, this message translates to:
  /// **'Título no permitido.'**
  String get errorContentBlockedTitle;

  /// No description provided for @errorContentBlockedDescription.
  ///
  /// In es, this message translates to:
  /// **'Descripción no permitida.'**
  String get errorContentBlockedDescription;

  /// No description provided for @errorUserBanned.
  ///
  /// In es, this message translates to:
  /// **'Tu usuario ha sido baneado de nuestra plataforma.'**
  String get errorUserBanned;

  /// No description provided for @placeTitleTooLong.
  ///
  /// In es, this message translates to:
  /// **'El título es demasiado largo (máx. 80 caracteres).'**
  String get placeTitleTooLong;

  /// No description provided for @placeDescriptionTooLong.
  ///
  /// In es, this message translates to:
  /// **'La descripción es demasiado larga (máx. 500 caracteres).'**
  String get placeDescriptionTooLong;

  /// No description provided for @errorNetworkFailed.
  ///
  /// In es, this message translates to:
  /// **'Error de conexión. Verifica tu internet e intenta de nuevo.'**
  String get errorNetworkFailed;

  /// No description provided for @errorAuthPopupClose.
  ///
  /// In es, this message translates to:
  /// **'La ventana de inicio de sesión con Google se cerró antes de completarse.'**
  String get errorAuthPopupClose;

  /// No description provided for @errorGoogleSignInInterrupted.
  ///
  /// In es, this message translates to:
  /// **'El inicio de sesión con Google se interrumpió. Intenta de nuevo.'**
  String get errorGoogleSignInInterrupted;

  /// No description provided for @errorGoogleSignInClientConfigurationError.
  ///
  /// In es, this message translates to:
  /// **'La configuración del inicio de sesión con Google no es válida.'**
  String get errorGoogleSignInClientConfigurationError;

  /// No description provided for @errorGoogleSignInProviderConfigurationError.
  ///
  /// In es, this message translates to:
  /// **'El inicio de sesión con Google no está disponible.'**
  String get errorGoogleSignInProviderConfigurationError;

  /// No description provided for @errorGoogleSignInUiUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo mostrar la pantalla de inicio de sesión con Google.'**
  String get errorGoogleSignInUiUnavailable;

  /// No description provided for @errorUserMismatch.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta de Google no coincide con el usuario esperado.'**
  String get errorUserMismatch;

  /// No description provided for @errorOverRequestRateLimit.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Espera un momento e inténtalo de nuevo.'**
  String get errorOverRequestRateLimit;

  /// No description provided for @errorSessionExpired.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión expiró o necesita internet. Inicia sesión de nuevo para continuar.'**
  String get errorSessionExpired;

  /// No description provided for @errorDeleteAccountPlacesHidden.
  ///
  /// In es, this message translates to:
  /// **'Tus lugares se eliminaron del mapa, pero no se pudo borrar la cuenta. Inténtalo de nuevo.'**
  String get errorDeleteAccountPlacesHidden;

  /// No description provided for @errorLicenseUnpaid.
  ///
  /// In es, this message translates to:
  /// **'Aún no se activa la licencia.'**
  String get errorLicenseUnpaid;

  /// No description provided for @errorLicenseNeedsApklisAuth.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión en Apklis y vuelve a intentarlo.'**
  String get errorLicenseNeedsApklisAuth;

  /// No description provided for @errorLicenseUnpublished.
  ///
  /// In es, this message translates to:
  /// **'La licencia todavía no está disponible.'**
  String get errorLicenseUnpublished;

  /// No description provided for @errorLicensePurchaseTimeout.
  ///
  /// In es, this message translates to:
  /// **'El pago tardó demasiado.'**
  String get errorLicensePurchaseTimeout;

  /// No description provided for @errorLicensePluginError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo comprobar la licencia.'**
  String get errorLicensePluginError;

  /// No description provided for @onboardingSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingPage1Title.
  ///
  /// In es, this message translates to:
  /// **'Encuentra dónde pagar'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage1Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Los lugares que aceptan transferencia están en el mapa.'**
  String get onboardingPage1Subtitle;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In es, this message translates to:
  /// **'Un mapa colaborativo'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage2Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Cualquiera puede ver los lugares y registrar otros nuevos.'**
  String get onboardingPage2Subtitle;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In es, this message translates to:
  /// **'Toca el mapa para registrar'**
  String get onboardingPage3Title;

  /// No description provided for @onboardingPage3Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Añade un lugar nuevo con un toque.'**
  String get onboardingPage3Subtitle;

  /// No description provided for @onboardingPage4Title.
  ///
  /// In es, this message translates to:
  /// **'Explora y guarda favoritos'**
  String get onboardingPage4Title;

  /// No description provided for @onboardingPage4Subtitle.
  ///
  /// In es, this message translates to:
  /// **'Navega cientos de lugares y marca los que te importan.'**
  String get onboardingPage4Subtitle;

  /// No description provided for @licenseTitle.
  ///
  /// In es, this message translates to:
  /// **'Licencia'**
  String get licenseTitle;

  /// No description provided for @licenseChecking.
  ///
  /// In es, this message translates to:
  /// **'Comprobando tu licencia…'**
  String get licenseChecking;

  /// No description provided for @licenseVerificationTitle.
  ///
  /// In es, this message translates to:
  /// **'Activa Paga Aquí'**
  String get licenseVerificationTitle;

  /// No description provided for @licenseVerificationSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu compra desbloquea la app y ayuda a mantener y mejorar un mapa útil para toda la comunidad.'**
  String get licenseVerificationSubtitle;

  /// No description provided for @licensePurchase.
  ///
  /// In es, this message translates to:
  /// **'Comprar licencia'**
  String get licensePurchase;

  /// No description provided for @licensePurchaseSuccess.
  ///
  /// In es, this message translates to:
  /// **'Licencia comprada correctamente.'**
  String get licensePurchaseSuccess;

  /// No description provided for @licenseRetry.
  ///
  /// In es, this message translates to:
  /// **'¿Ya compraste? Verificar licencia'**
  String get licenseRetry;

  /// No description provided for @licenseOpenApklis.
  ///
  /// In es, this message translates to:
  /// **'Abrir Apklis'**
  String get licenseOpenApklis;

  /// No description provided for @licensePaymentGuideLink.
  ///
  /// In es, this message translates to:
  /// **'¿Problemas para pagar? Ver la guía paso a paso'**
  String get licensePaymentGuideLink;

  /// No description provided for @licensePaymentGuideLaunchError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el enlace. Comprueba que tengas la app o el navegador disponible.'**
  String get licensePaymentGuideLaunchError;

  /// No description provided for @licenseContactHelpLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Necesitas ayuda?'**
  String get licenseContactHelpLabel;

  /// No description provided for @licenseUnpaidTitle.
  ///
  /// In es, this message translates to:
  /// **'Se requiere licencia'**
  String get licenseUnpaidTitle;

  /// No description provided for @licenseUnpaidBody.
  ///
  /// In es, this message translates to:
  /// **'Necesitas Apklis instalada y una sesión iniciada.'**
  String get licenseUnpaidBody;

  /// No description provided for @licenseNeedsAuthTitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión en Apklis'**
  String get licenseNeedsAuthTitle;

  /// No description provided for @licenseNeedsAuthBody.
  ///
  /// In es, this message translates to:
  /// **'Abre Apklis, entra y vuelve a comprobar.'**
  String get licenseNeedsAuthBody;

  /// No description provided for @licenseUnpublishedTitle.
  ///
  /// In es, this message translates to:
  /// **'Licencias no publicadas'**
  String get licenseUnpublishedTitle;

  /// No description provided for @licenseUnpublishedBody.
  ///
  /// In es, this message translates to:
  /// **'El grupo de licencias aún no está publicado en la consola de Apklis. Inténtalo más tarde.'**
  String get licenseUnpublishedBody;

  /// No description provided for @licensePluginErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo verificar'**
  String get licensePluginErrorTitle;

  /// No description provided for @licensePluginErrorBody.
  ///
  /// In es, this message translates to:
  /// **'Revisa la conexión y que Apklis esté instalada.'**
  String get licensePluginErrorBody;

  /// No description provided for @licensePurchaseTimeoutBody.
  ///
  /// In es, this message translates to:
  /// **'El pago tardó demasiado. Inténtalo de nuevo.'**
  String get licensePurchaseTimeoutBody;

  /// No description provided for @licenseTipsHelpLink.
  ///
  /// In es, this message translates to:
  /// **'¿Problemas para pagar o activar? Ver consejos'**
  String get licenseTipsHelpLink;

  /// No description provided for @licenseTipsGotIt.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get licenseTipsGotIt;

  /// No description provided for @licenseTipsTitle.
  ///
  /// In es, this message translates to:
  /// **'¿La verificación falla? Transfermóvil puede demorar en avisar a Apklis.'**
  String get licenseTipsTitle;

  /// No description provided for @licenseTipsWhy.
  ///
  /// In es, this message translates to:
  /// **'Algunos consejos útiles:'**
  String get licenseTipsWhy;

  /// No description provided for @licenseTipKeepApklisOpen.
  ///
  /// In es, this message translates to:
  /// **'Mantén Apklis abierta en segundo plano con la cuenta que hizo la compra.'**
  String get licenseTipKeepApklisOpen;

  /// No description provided for @licenseTipRelogin.
  ///
  /// In es, this message translates to:
  /// **'Si aún no aparece como activa, cierra sesión en Apklis y vuelve a entrar.'**
  String get licenseTipRelogin;

  /// No description provided for @licenseTipWaitHour.
  ///
  /// In es, this message translates to:
  /// **'La activación puede tardar un poco en completarse. Espera una hora y vuelve a intentarlo.'**
  String get licenseTipWaitHour;

  /// No description provided for @licenseHeroSemantics.
  ///
  /// In es, this message translates to:
  /// **'Licencia'**
  String get licenseHeroSemantics;

  /// No description provided for @maintenanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Estamos en mantenimiento'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceBody.
  ///
  /// In es, this message translates to:
  /// **'Estamos haciendo correcciones en Paga Aquí. Por ahora la app no está disponible.'**
  String get maintenanceBody;

  /// No description provided for @maintenanceAnimationSemantics.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get maintenanceAnimationSemantics;

  /// No description provided for @connectionErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get connectionErrorTitle;

  /// No description provided for @connectionErrorAnimationSemantics.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet'**
  String get connectionErrorAnimationSemantics;

  /// No description provided for @accessVerificationErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No pudimos verificar tu acceso'**
  String get accessVerificationErrorTitle;

  /// No description provided for @accessVerificationErrorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un problema al confirmar este dispositivo. Inténtalo de nuevo para continuar.'**
  String get accessVerificationErrorSubtitle;

  /// No description provided for @accessVerificationErrorAnimationSemantics.
  ///
  /// In es, this message translates to:
  /// **'Acceso no verificado'**
  String get accessVerificationErrorAnimationSemantics;

  /// No description provided for @trialIntroEyebrow.
  ///
  /// In es, this message translates to:
  /// **'PRUEBA DE 3 DÍAS'**
  String get trialIntroEyebrow;

  /// No description provided for @trialIntroTitle.
  ///
  /// In es, this message translates to:
  /// **'Explora Paga Aquí sin límites'**
  String get trialIntroTitle;

  /// No description provided for @trialIntroBody.
  ///
  /// In es, this message translates to:
  /// **'Activa 72 horas de acceso completo al mapa para ver lugares en los que pagar por transferencia en todo el país.'**
  String get trialIntroBody;

  /// No description provided for @trialIntroDurationTitle.
  ///
  /// In es, this message translates to:
  /// **'72 horas'**
  String get trialIntroDurationTitle;

  /// No description provided for @trialIntroDurationBody.
  ///
  /// In es, this message translates to:
  /// **'Desde que la actives'**
  String get trialIntroDurationBody;

  /// No description provided for @trialIntroAccessTitle.
  ///
  /// In es, this message translates to:
  /// **'Mapa completo'**
  String get trialIntroAccessTitle;

  /// No description provided for @trialIntroOnlineNote.
  ///
  /// In es, this message translates to:
  /// **'Se necesita conexión para validar el período de prueba.'**
  String get trialIntroOnlineNote;

  /// No description provided for @trialStart.
  ///
  /// In es, this message translates to:
  /// **'Iniciar prueba'**
  String get trialStart;

  /// No description provided for @trialIntroHeroSemantics.
  ///
  /// In es, this message translates to:
  /// **'Tres días de prueba'**
  String get trialIntroHeroSemantics;

  /// No description provided for @trialModeLabel.
  ///
  /// In es, this message translates to:
  /// **'Período de prueba'**
  String get trialModeLabel;

  /// No description provided for @trialDaysRemaining.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{1 día restante} other{{days} días restantes}}'**
  String trialDaysRemaining(int days);

  /// No description provided for @trialBuy.
  ///
  /// In es, this message translates to:
  /// **'Comprar'**
  String get trialBuy;

  /// No description provided for @upgradeDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualiza Paga Aquí'**
  String get upgradeDialogTitle;

  /// No description provided for @upgradeDialogBody.
  ///
  /// In es, this message translates to:
  /// **'Hay una nueva versión de {appName}. Versión {storeVersion} disponible (tienes {installedVersion}).'**
  String upgradeDialogBody(
    String appName,
    String storeVersion,
    String installedVersion,
  );

  /// No description provided for @upgradeDialogPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres actualizar ahora?'**
  String get upgradeDialogPrompt;

  /// No description provided for @upgradeDialogReleaseNotes.
  ///
  /// In es, this message translates to:
  /// **'Novedades'**
  String get upgradeDialogReleaseNotes;

  /// No description provided for @upgradeDialogIgnore.
  ///
  /// In es, this message translates to:
  /// **'Ignorar'**
  String get upgradeDialogIgnore;

  /// No description provided for @upgradeDialogLater.
  ///
  /// In es, this message translates to:
  /// **'Más tarde'**
  String get upgradeDialogLater;

  /// No description provided for @upgradeDialogUpdate.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get upgradeDialogUpdate;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

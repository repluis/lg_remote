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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  /// **'LG Remote'**
  String get appTitle;

  /// No description provided for @remotePageTitle.
  ///
  /// In es, this message translates to:
  /// **'Control Remoto'**
  String get remotePageTitle;

  /// No description provided for @controlMode.
  ///
  /// In es, this message translates to:
  /// **'Modo de control'**
  String get controlMode;

  /// No description provided for @controlModeAuto.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get controlModeAuto;

  /// No description provided for @controlModeIrOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo infrarrojo'**
  String get controlModeIrOnly;

  /// No description provided for @controlModeWifiOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo Wi‑Fi'**
  String get controlModeWifiOnly;

  /// No description provided for @irStatus.
  ///
  /// In es, this message translates to:
  /// **'IR'**
  String get irStatus;

  /// No description provided for @wifiStatus.
  ///
  /// In es, this message translates to:
  /// **'Wi‑Fi'**
  String get wifiStatus;

  /// No description provided for @irUp.
  ///
  /// In es, this message translates to:
  /// **'IR activo'**
  String get irUp;

  /// No description provided for @irDown.
  ///
  /// In es, this message translates to:
  /// **'IR inactivo'**
  String get irDown;

  /// No description provided for @wifiUp.
  ///
  /// In es, this message translates to:
  /// **'Wi‑Fi activo'**
  String get wifiUp;

  /// No description provided for @wifiDown.
  ///
  /// In es, this message translates to:
  /// **'Wi‑Fi inactivo'**
  String get wifiDown;

  /// No description provided for @keyPower.
  ///
  /// In es, this message translates to:
  /// **'Encendido'**
  String get keyPower;

  /// No description provided for @keyVolumeUp.
  ///
  /// In es, this message translates to:
  /// **'Subir volumen'**
  String get keyVolumeUp;

  /// No description provided for @keyVolumeDown.
  ///
  /// In es, this message translates to:
  /// **'Bajar volumen'**
  String get keyVolumeDown;

  /// No description provided for @keyUp.
  ///
  /// In es, this message translates to:
  /// **'Arriba'**
  String get keyUp;

  /// No description provided for @keyDown.
  ///
  /// In es, this message translates to:
  /// **'Abajo'**
  String get keyDown;

  /// No description provided for @keyLeft.
  ///
  /// In es, this message translates to:
  /// **'Izquierda'**
  String get keyLeft;

  /// No description provided for @keyRight.
  ///
  /// In es, this message translates to:
  /// **'Derecha'**
  String get keyRight;

  /// No description provided for @keyOk.
  ///
  /// In es, this message translates to:
  /// **'OK'**
  String get keyOk;

  /// No description provided for @keyBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get keyBack;

  /// No description provided for @keyHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get keyHome;

  /// No description provided for @keyYoutube.
  ///
  /// In es, this message translates to:
  /// **'YouTube'**
  String get keyYoutube;

  /// No description provided for @sentVia.
  ///
  /// In es, this message translates to:
  /// **'Enviado por {channel}'**
  String sentVia(Object channel);

  /// No description provided for @channelIr.
  ///
  /// In es, this message translates to:
  /// **'IR'**
  String get channelIr;

  /// No description provided for @channelWifi.
  ///
  /// In es, this message translates to:
  /// **'Wi‑Fi'**
  String get channelWifi;

  /// No description provided for @noChannelAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay canal disponible para esta tecla'**
  String get noChannelAvailable;

  /// No description provided for @addTvTitle.
  ///
  /// In es, this message translates to:
  /// **'Agregar TV por IP'**
  String get addTvTitle;

  /// No description provided for @addTvDescription.
  ///
  /// In es, this message translates to:
  /// **'Ingresa la dirección IP de tu TV LG webOS en la red local.'**
  String get addTvDescription;

  /// No description provided for @addTvIpLabel.
  ///
  /// In es, this message translates to:
  /// **'Dirección IP'**
  String get addTvIpLabel;

  /// No description provided for @addTvIpRequired.
  ///
  /// In es, this message translates to:
  /// **'La IP es obligatoria'**
  String get addTvIpRequired;

  /// No description provided for @addTvIpInvalid.
  ///
  /// In es, this message translates to:
  /// **'IP inválida (formato: 192.168.x.x)'**
  String get addTvIpInvalid;

  /// No description provided for @addTvNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre (opcional)'**
  String get addTvNameLabel;

  /// No description provided for @addTvNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: LG Sala'**
  String get addTvNameHint;

  /// No description provided for @addTvConnectButton.
  ///
  /// In es, this message translates to:
  /// **'Conectar'**
  String get addTvConnectButton;

  /// No description provided for @devicesPageTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis televisores'**
  String get devicesPageTitle;

  /// No description provided for @devicesSavedTitle.
  ///
  /// In es, this message translates to:
  /// **'Televisores guardados'**
  String get devicesSavedTitle;

  /// No description provided for @devicesAddTvButton.
  ///
  /// In es, this message translates to:
  /// **'Agregar por IP'**
  String get devicesAddTvButton;

  /// No description provided for @devicesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'No hay televisores guardados'**
  String get devicesEmptyTitle;

  /// No description provided for @devicesEmptyDescription.
  ///
  /// In es, this message translates to:
  /// **'No encontramos TVs. Revisa que estén en la misma red Wi‑Fi o agrégalo manualmente.'**
  String get devicesEmptyDescription;

  /// No description provided for @devicesLastConnected.
  ///
  /// In es, this message translates to:
  /// **'Última conexión: {date}'**
  String devicesLastConnected(Object date);

  /// No description provided for @devicesRename.
  ///
  /// In es, this message translates to:
  /// **'Renombrar'**
  String get devicesRename;

  /// No description provided for @devicesForget.
  ///
  /// In es, this message translates to:
  /// **'Olvidar'**
  String get devicesForget;

  /// No description provided for @devicesRenameDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Renombrar TV'**
  String get devicesRenameDialogTitle;

  /// No description provided for @devicesRenameDialogLabel.
  ///
  /// In es, this message translates to:
  /// **'Nuevo nombre'**
  String get devicesRenameDialogLabel;

  /// No description provided for @devicesForgetDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Olvidar TV'**
  String get devicesForgetDialogTitle;

  /// No description provided for @devicesForgetDialogDescription.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{name}\"? Se borrará el emparejamiento y la clave guardada.'**
  String devicesForgetDialogDescription(Object name);

  /// No description provided for @pairingTitle.
  ///
  /// In es, this message translates to:
  /// **'Emparejando con TV'**
  String get pairingTitle;

  /// No description provided for @pairingConnecting.
  ///
  /// In es, this message translates to:
  /// **'Conectando con {ip}…'**
  String pairingConnecting(Object ip);

  /// No description provided for @pairingWaitingTitle.
  ///
  /// In es, this message translates to:
  /// **'Acepta en tu TV'**
  String get pairingWaitingTitle;

  /// No description provided for @pairingWaitingDescription.
  ///
  /// In es, this message translates to:
  /// **'Usa el control remoto físico para aceptar la solicitud de emparejamiento.'**
  String get pairingWaitingDescription;

  /// No description provided for @pairingCountdown.
  ///
  /// In es, this message translates to:
  /// **'{seconds}s'**
  String pairingCountdown(Object seconds);

  /// No description provided for @pairingSuccessTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Emparejado!'**
  String get pairingSuccessTitle;

  /// No description provided for @pairingSuccessDescription.
  ///
  /// In es, this message translates to:
  /// **'Redirigiendo al control remoto…'**
  String get pairingSuccessDescription;

  /// No description provided for @pairingErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'Error de emparejamiento'**
  String get pairingErrorTitle;

  /// No description provided for @pairingErrorUnknown.
  ///
  /// In es, this message translates to:
  /// **'Error desconocido'**
  String get pairingErrorUnknown;

  /// No description provided for @pairingRetryButton.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get pairingRetryButton;

  /// No description provided for @pairingBackButton.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get pairingBackButton;

  /// No description provided for @remoteTabControl.
  ///
  /// In es, this message translates to:
  /// **'Control'**
  String get remoteTabControl;

  /// No description provided for @remoteTabTouchpad.
  ///
  /// In es, this message translates to:
  /// **'Touchpad'**
  String get remoteTabTouchpad;

  /// No description provided for @remoteTabApps.
  ///
  /// In es, this message translates to:
  /// **'Apps'**
  String get remoteTabApps;

  /// No description provided for @remoteTouchpadRequiresWifi.
  ///
  /// In es, this message translates to:
  /// **'Touchpad requiere Wi‑Fi'**
  String get remoteTouchpadRequiresWifi;

  /// No description provided for @remoteTouchpadRequiresWifiDescription.
  ///
  /// In es, this message translates to:
  /// **'Conecta tu TV por Wi‑Fi para usar el touchpad.'**
  String get remoteTouchpadRequiresWifiDescription;

  /// No description provided for @remoteTouchpadComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Touchpad próximamente (Fase 5)'**
  String get remoteTouchpadComingSoon;

  /// No description provided for @remoteAppsRequiresWifi.
  ///
  /// In es, this message translates to:
  /// **'Apps requiere Wi‑Fi'**
  String get remoteAppsRequiresWifi;

  /// No description provided for @remoteAppsRequiresWifiDescription.
  ///
  /// In es, this message translates to:
  /// **'Conecta tu TV por Wi‑Fi para ver y lanzar apps.'**
  String get remoteAppsRequiresWifiDescription;

  /// No description provided for @remoteAppsComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Apps próximamente (Fase 5)'**
  String get remoteAppsComingSoon;

  /// No description provided for @remoteKeyboardTitle.
  ///
  /// In es, this message translates to:
  /// **'Teclado'**
  String get remoteKeyboardTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente en Fase 5'**
  String get settingsComingSoon;

  /// No description provided for @irInfo.
  ///
  /// In es, this message translates to:
  /// **'El infrarrojo requiere un celular con emisor IR. Funciona sin red.'**
  String get irInfo;

  /// No description provided for @wifiInfo.
  ///
  /// In es, this message translates to:
  /// **'Wi‑Fi requiere que el celular y el TV estén en la misma red local. LG Connect Apps debe estar activado en el TV.'**
  String get wifiInfo;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @ok.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get ok;

  /// No description provided for @settingsControlSection.
  ///
  /// In es, this message translates to:
  /// **'Control'**
  String get settingsControlSection;

  /// No description provided for @settingsIrDiagnostics.
  ///
  /// In es, this message translates to:
  /// **'Diagnóstico de infrarrojo'**
  String get settingsIrDiagnostics;

  /// No description provided for @settingsIrDiagnosticsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Prueba cada código IR con tu TV'**
  String get settingsIrDiagnosticsSubtitle;

  /// No description provided for @settingsNoIr.
  ///
  /// In es, this message translates to:
  /// **'Este celular no tiene emisor infrarrojo'**
  String get settingsNoIr;

  /// No description provided for @irDiagTitle.
  ///
  /// In es, this message translates to:
  /// **'Diagnóstico IR'**
  String get irDiagTitle;

  /// No description provided for @irDiagEmitter.
  ///
  /// In es, this message translates to:
  /// **'Emisor IR'**
  String get irDiagEmitter;

  /// No description provided for @irDiagYes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get irDiagYes;

  /// No description provided for @irDiagNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get irDiagNo;

  /// No description provided for @irDiagFrequencies.
  ///
  /// In es, this message translates to:
  /// **'Frecuencias soportadas'**
  String get irDiagFrequencies;

  /// No description provided for @irDiagCodes.
  ///
  /// In es, this message translates to:
  /// **'Códigos de LG'**
  String get irDiagCodes;

  /// No description provided for @irDiagTest.
  ///
  /// In es, this message translates to:
  /// **'Probar'**
  String get irDiagTest;

  /// No description provided for @irDiagWorks.
  ///
  /// In es, this message translates to:
  /// **'Funciona'**
  String get irDiagWorks;

  /// No description provided for @irDiagFails.
  ///
  /// In es, this message translates to:
  /// **'No funciona'**
  String get irDiagFails;

  /// No description provided for @irDiagSent.
  ///
  /// In es, this message translates to:
  /// **'Señal enviada'**
  String get irDiagSent;

  /// No description provided for @irDiagCustomTitle.
  ///
  /// In es, this message translates to:
  /// **'Código personalizado'**
  String get irDiagCustomTitle;

  /// No description provided for @irDiagAddress.
  ///
  /// In es, this message translates to:
  /// **'Dirección (hex)'**
  String get irDiagAddress;

  /// No description provided for @irDiagCommand.
  ///
  /// In es, this message translates to:
  /// **'Comando (hex)'**
  String get irDiagCommand;

  /// No description provided for @irDiagSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get irDiagSend;

  /// No description provided for @irDiagInvalidHex.
  ///
  /// In es, this message translates to:
  /// **'Valor hex inválido (00–FF)'**
  String get irDiagInvalidHex;

  /// No description provided for @irDiagOverride.
  ///
  /// In es, this message translates to:
  /// **'Cambiar código'**
  String get irDiagOverride;

  /// No description provided for @irDiagOverrideSaved.
  ///
  /// In es, this message translates to:
  /// **'Código guardado'**
  String get irDiagOverrideSaved;

  /// No description provided for @irDiagReset.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get irDiagReset;

  /// No description provided for @irDiagSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get irDiagSave;

  /// No description provided for @irDiagCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get irDiagCancel;

  /// No description provided for @reasonRequiresWifi.
  ///
  /// In es, this message translates to:
  /// **'Requiere Wi‑Fi'**
  String get reasonRequiresWifi;

  /// No description provided for @reasonRequiresIr.
  ///
  /// In es, this message translates to:
  /// **'Requiere infrarrojo'**
  String get reasonRequiresIr;

  /// No description provided for @reasonRequiresWifiOrIr.
  ///
  /// In es, this message translates to:
  /// **'Requiere Wi‑Fi o infrarrojo'**
  String get reasonRequiresWifiOrIr;

  /// No description provided for @reasonRequiresIrOrMac.
  ///
  /// In es, this message translates to:
  /// **'Requiere infrarrojo o la MAC del TV (Wake‑on‑LAN)'**
  String get reasonRequiresIrOrMac;

  /// No description provided for @reasonRequiresMac.
  ///
  /// In es, this message translates to:
  /// **'Requiere la MAC del TV (Wake‑on‑LAN)'**
  String get reasonRequiresMac;

  /// No description provided for @statusAvailable.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get statusAvailable;

  /// No description provided for @statusConnecting.
  ///
  /// In es, this message translates to:
  /// **'Conectando…'**
  String get statusConnecting;

  /// No description provided for @statusUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No disponible'**
  String get statusUnavailable;

  /// No description provided for @wifiRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar conexión'**
  String get wifiRetry;

  /// No description provided for @fallbackUsed.
  ///
  /// In es, this message translates to:
  /// **'Se envió por {channel} (respaldo)'**
  String fallbackUsed(String channel);

  /// No description provided for @wolSent.
  ///
  /// In es, this message translates to:
  /// **'Wake‑on‑LAN enviado. Esperando al TV…'**
  String get wolSent;

  /// No description provided for @powerOnSent.
  ///
  /// In es, this message translates to:
  /// **'Encendiendo el TV…'**
  String get powerOnSent;

  /// No description provided for @failureTvNotReachable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con el TV'**
  String get failureTvNotReachable;

  /// No description provided for @failureTimeout.
  ///
  /// In es, this message translates to:
  /// **'El TV no respondió a tiempo'**
  String get failureTimeout;

  /// No description provided for @failureNotPaired.
  ///
  /// In es, this message translates to:
  /// **'El TV no está emparejado'**
  String get failureNotPaired;

  /// No description provided for @failureIrNotSupported.
  ///
  /// In es, this message translates to:
  /// **'Este celular no tiene infrarrojo'**
  String get failureIrNotSupported;

  /// No description provided for @failureUnsupportedKey.
  ///
  /// In es, this message translates to:
  /// **'Esta tecla no está disponible por ese canal'**
  String get failureUnsupportedKey;

  /// No description provided for @failureUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Error inesperado'**
  String get failureUnexpected;

  /// No description provided for @settingsTvSection.
  ///
  /// In es, this message translates to:
  /// **'Televisor'**
  String get settingsTvSection;

  /// No description provided for @settingsNoTv.
  ///
  /// In es, this message translates to:
  /// **'No hay un TV seleccionado'**
  String get settingsNoTv;

  /// No description provided for @settingsTvIp.
  ///
  /// In es, this message translates to:
  /// **'IP'**
  String get settingsTvIp;

  /// No description provided for @settingsTvMac.
  ///
  /// In es, this message translates to:
  /// **'MAC (Wake‑on‑LAN)'**
  String get settingsTvMac;

  /// No description provided for @settingsTvMacUnknown.
  ///
  /// In es, this message translates to:
  /// **'Sin MAC: se detecta al conectar por Wi‑Fi o escríbela'**
  String get settingsTvMacUnknown;

  /// No description provided for @settingsTvMacHint.
  ///
  /// In es, this message translates to:
  /// **'AA:BB:CC:DD:EE:FF'**
  String get settingsTvMacHint;

  /// No description provided for @settingsTvMacInvalid.
  ///
  /// In es, this message translates to:
  /// **'MAC inválida'**
  String get settingsTvMacInvalid;

  /// No description provided for @settingsTvMacHelp.
  ///
  /// In es, this message translates to:
  /// **'Para encender por red, activa en el TV: Ajustes → General → Dispositivos → Encender con Wi‑Fi (o Mobile TV On).'**
  String get settingsTvMacHelp;

  /// No description provided for @settingsTvMacClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get settingsTvMacClear;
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

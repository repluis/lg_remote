// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'LG Remote';

  @override
  String get remotePageTitle => 'Control Remoto';

  @override
  String get controlMode => 'Modo de control';

  @override
  String get controlModeAuto => 'Automático';

  @override
  String get controlModeIrOnly => 'Solo infrarrojo';

  @override
  String get controlModeWifiOnly => 'Solo Wi‑Fi';

  @override
  String get irStatus => 'IR';

  @override
  String get wifiStatus => 'Wi‑Fi';

  @override
  String get irUp => 'IR activo';

  @override
  String get irDown => 'IR inactivo';

  @override
  String get wifiUp => 'Wi‑Fi activo';

  @override
  String get wifiDown => 'Wi‑Fi inactivo';

  @override
  String get keyPower => 'Encendido';

  @override
  String get keyVolumeUp => 'Subir volumen';

  @override
  String get keyVolumeDown => 'Bajar volumen';

  @override
  String get keyUp => 'Arriba';

  @override
  String get keyDown => 'Abajo';

  @override
  String get keyLeft => 'Izquierda';

  @override
  String get keyRight => 'Derecha';

  @override
  String get keyOk => 'OK';

  @override
  String get keyBack => 'Atrás';

  @override
  String get keyHome => 'Inicio';

  @override
  String get keyYoutube => 'YouTube';

  @override
  String sentVia(Object channel) {
    return 'Enviado por $channel';
  }

  @override
  String get channelIr => 'IR';

  @override
  String get channelWifi => 'Wi‑Fi';

  @override
  String get noChannelAvailable => 'No hay canal disponible para esta tecla';

  @override
  String get addTvTitle => 'Agregar TV por IP';

  @override
  String get addTvDescription =>
      'Ingresa la dirección IP de tu TV LG webOS en la red local.';

  @override
  String get addTvIpLabel => 'Dirección IP';

  @override
  String get addTvIpRequired => 'La IP es obligatoria';

  @override
  String get addTvIpInvalid => 'IP inválida (formato: 192.168.x.x)';

  @override
  String get addTvNameLabel => 'Nombre (opcional)';

  @override
  String get addTvNameHint => 'Ej: LG Sala';

  @override
  String get addTvConnectButton => 'Conectar';

  @override
  String get devicesPageTitle => 'Mis televisores';

  @override
  String get devicesSavedTitle => 'Televisores guardados';

  @override
  String get devicesAddTvButton => 'Agregar por IP';

  @override
  String get devicesEmptyTitle => 'No hay televisores guardados';

  @override
  String get devicesEmptyDescription =>
      'No encontramos TVs. Revisa que estén en la misma red Wi‑Fi o agrégalo manualmente.';

  @override
  String devicesLastConnected(Object date) {
    return 'Última conexión: $date';
  }

  @override
  String get devicesRename => 'Renombrar';

  @override
  String get devicesForget => 'Olvidar';

  @override
  String get devicesRenameDialogTitle => 'Renombrar TV';

  @override
  String get devicesRenameDialogLabel => 'Nuevo nombre';

  @override
  String get devicesForgetDialogTitle => 'Olvidar TV';

  @override
  String devicesForgetDialogDescription(Object name) {
    return '¿Eliminar \"$name\"? Se borrará el emparejamiento y la clave guardada.';
  }

  @override
  String get pairingTitle => 'Emparejando con TV';

  @override
  String pairingConnecting(Object ip) {
    return 'Conectando con $ip…';
  }

  @override
  String get pairingWaitingTitle => 'Acepta en tu TV';

  @override
  String get pairingWaitingDescription =>
      'Usa el control remoto físico para aceptar la solicitud de emparejamiento.';

  @override
  String pairingCountdown(Object seconds) {
    return '${seconds}s';
  }

  @override
  String get pairingSuccessTitle => '¡Emparejado!';

  @override
  String get pairingSuccessDescription => 'Redirigiendo al control remoto…';

  @override
  String get pairingErrorTitle => 'Error de emparejamiento';

  @override
  String get pairingErrorUnknown => 'Error desconocido';

  @override
  String get pairingRetryButton => 'Reintentar';

  @override
  String get pairingBackButton => 'Volver';

  @override
  String get remoteTabControl => 'Control';

  @override
  String get remoteTabTouchpad => 'Touchpad';

  @override
  String get remoteTabApps => 'Apps';

  @override
  String get remoteTouchpadRequiresWifi => 'Touchpad requiere Wi‑Fi';

  @override
  String get remoteTouchpadRequiresWifiDescription =>
      'Conecta tu TV por Wi‑Fi para usar el touchpad.';

  @override
  String get remoteTouchpadComingSoon => 'Touchpad próximamente (Fase 5)';

  @override
  String get remoteAppsRequiresWifi => 'Apps requiere Wi‑Fi';

  @override
  String get remoteAppsRequiresWifiDescription =>
      'Conecta tu TV por Wi‑Fi para ver y lanzar apps.';

  @override
  String get remoteAppsComingSoon => 'Apps próximamente (Fase 5)';

  @override
  String get remoteKeyboardTitle => 'Teclado';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsComingSoon => 'Próximamente en Fase 5';

  @override
  String get irInfo =>
      'El infrarrojo requiere un celular con emisor IR. Funciona sin red.';

  @override
  String get wifiInfo =>
      'Wi‑Fi requiere que el celular y el TV estén en la misma red local. LG Connect Apps debe estar activado en el TV.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get ok => 'Aceptar';

  @override
  String get settingsControlSection => 'Control';

  @override
  String get settingsIrDiagnostics => 'Diagnóstico de infrarrojo';

  @override
  String get settingsIrDiagnosticsSubtitle => 'Prueba cada código IR con tu TV';

  @override
  String get settingsNoIr => 'Este celular no tiene emisor infrarrojo';

  @override
  String get irDiagTitle => 'Diagnóstico IR';

  @override
  String get irDiagEmitter => 'Emisor IR';

  @override
  String get irDiagYes => 'Sí';

  @override
  String get irDiagNo => 'No';

  @override
  String get irDiagFrequencies => 'Frecuencias soportadas';

  @override
  String get irDiagCodes => 'Códigos de LG';

  @override
  String get irDiagTest => 'Probar';

  @override
  String get irDiagWorks => 'Funciona';

  @override
  String get irDiagFails => 'No funciona';

  @override
  String get irDiagSent => 'Señal enviada';

  @override
  String get irDiagCustomTitle => 'Código personalizado';

  @override
  String get irDiagAddress => 'Dirección (hex)';

  @override
  String get irDiagCommand => 'Comando (hex)';

  @override
  String get irDiagSend => 'Enviar';

  @override
  String get irDiagInvalidHex => 'Valor hex inválido (00–FF)';

  @override
  String get irDiagOverride => 'Cambiar código';

  @override
  String get irDiagOverrideSaved => 'Código guardado';

  @override
  String get irDiagReset => 'Restaurar';

  @override
  String get irDiagSave => 'Guardar';

  @override
  String get irDiagCancel => 'Cancelar';

  @override
  String get reasonRequiresWifi => 'Requiere Wi‑Fi';

  @override
  String get reasonRequiresIr => 'Requiere infrarrojo';

  @override
  String get reasonRequiresWifiOrIr => 'Requiere Wi‑Fi o infrarrojo';

  @override
  String get reasonRequiresIrOrMac =>
      'Requiere infrarrojo o la MAC del TV (Wake‑on‑LAN)';

  @override
  String get reasonRequiresMac => 'Requiere la MAC del TV (Wake‑on‑LAN)';

  @override
  String get statusAvailable => 'Activo';

  @override
  String get statusConnecting => 'Conectando…';

  @override
  String get statusUnavailable => 'No disponible';

  @override
  String get wifiRetry => 'Reintentar conexión';

  @override
  String fallbackUsed(String channel) {
    return 'Se envió por $channel (respaldo)';
  }

  @override
  String get wolSent => 'Wake‑on‑LAN enviado. Esperando al TV…';

  @override
  String get powerOnSent => 'Encendiendo el TV…';

  @override
  String get failureTvNotReachable => 'No se pudo conectar con el TV';

  @override
  String get failureTimeout => 'El TV no respondió a tiempo';

  @override
  String get failureNotPaired => 'El TV no está emparejado';

  @override
  String get failureIrNotSupported => 'Este celular no tiene infrarrojo';

  @override
  String get failureUnsupportedKey =>
      'Esta tecla no está disponible por ese canal';

  @override
  String get failureUnexpected => 'Error inesperado';

  @override
  String get settingsTvSection => 'Televisor';

  @override
  String get settingsNoTv => 'No hay un TV seleccionado';

  @override
  String get settingsTvIp => 'IP';

  @override
  String get settingsTvMac => 'MAC (Wake‑on‑LAN)';

  @override
  String get settingsTvMacUnknown =>
      'Sin MAC: se detecta al conectar por Wi‑Fi o escríbela';

  @override
  String get settingsTvMacHint => 'AA:BB:CC:DD:EE:FF';

  @override
  String get settingsTvMacInvalid => 'MAC inválida';

  @override
  String get settingsTvMacHelp =>
      'Para encender por red, activa en el TV: Ajustes → General → Dispositivos → Encender con Wi‑Fi (o Mobile TV On).';

  @override
  String get settingsTvMacClear => 'Borrar';
}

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
}

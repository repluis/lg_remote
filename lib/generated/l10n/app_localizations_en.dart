// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LG Remote';

  @override
  String get remotePageTitle => 'Remote Control';

  @override
  String get controlMode => 'Control mode';

  @override
  String get controlModeAuto => 'Auto';

  @override
  String get controlModeIrOnly => 'IR only';

  @override
  String get controlModeWifiOnly => 'Wi‑Fi only';

  @override
  String get irStatus => 'IR';

  @override
  String get wifiStatus => 'Wi‑Fi';

  @override
  String get irUp => 'IR active';

  @override
  String get irDown => 'IR inactive';

  @override
  String get wifiUp => 'Wi‑Fi active';

  @override
  String get wifiDown => 'Wi‑Fi inactive';

  @override
  String get keyPower => 'Power';

  @override
  String get keyVolumeUp => 'Volume up';

  @override
  String get keyVolumeDown => 'Volume down';

  @override
  String get keyUp => 'Up';

  @override
  String get keyDown => 'Down';

  @override
  String get keyLeft => 'Left';

  @override
  String get keyRight => 'Right';

  @override
  String get keyOk => 'OK';

  @override
  String get keyBack => 'Back';

  @override
  String get keyHome => 'Home';

  @override
  String get keyYoutube => 'YouTube';

  @override
  String sentVia(Object channel) {
    return 'Sent via $channel';
  }

  @override
  String get channelIr => 'IR';

  @override
  String get channelWifi => 'Wi‑Fi';

  @override
  String get noChannelAvailable => 'No channel available for this key';
}

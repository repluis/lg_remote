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

  @override
  String get addTvTitle => 'Add TV by IP';

  @override
  String get addTvDescription =>
      'Enter your LG webOS TV\'s IP address on the local network.';

  @override
  String get addTvIpLabel => 'IP Address';

  @override
  String get addTvIpRequired => 'IP is required';

  @override
  String get addTvIpInvalid => 'Invalid IP (format: 192.168.x.x)';

  @override
  String get addTvNameLabel => 'Name (optional)';

  @override
  String get addTvNameHint => 'e.g. Living Room TV';

  @override
  String get addTvConnectButton => 'Connect';

  @override
  String get devicesPageTitle => 'My TVs';

  @override
  String get devicesSavedTitle => 'Saved TVs';

  @override
  String get devicesAddTvButton => 'Add by IP';

  @override
  String get devicesEmptyTitle => 'No TVs saved';

  @override
  String get devicesEmptyDescription =>
      'No TVs found. Check they\'re on the same Wi‑Fi or add manually.';

  @override
  String devicesLastConnected(Object date) {
    return 'Last connected: $date';
  }

  @override
  String get devicesRename => 'Rename';

  @override
  String get devicesForget => 'Forget';

  @override
  String get devicesRenameDialogTitle => 'Rename TV';

  @override
  String get devicesRenameDialogLabel => 'New name';

  @override
  String get devicesForgetDialogTitle => 'Forget TV';

  @override
  String devicesForgetDialogDescription(Object name) {
    return 'Remove \"$name\"? Pairing and stored key will be deleted.';
  }

  @override
  String get pairingTitle => 'Pairing with TV';

  @override
  String pairingConnecting(Object ip) {
    return 'Connecting to $ip…';
  }

  @override
  String get pairingWaitingTitle => 'Accept on your TV';

  @override
  String get pairingWaitingDescription =>
      'Use the physical remote to accept the pairing request.';

  @override
  String pairingCountdown(Object seconds) {
    return '${seconds}s';
  }

  @override
  String get pairingSuccessTitle => 'Paired!';

  @override
  String get pairingSuccessDescription => 'Redirecting to remote…';

  @override
  String get pairingErrorTitle => 'Pairing Error';

  @override
  String get pairingErrorUnknown => 'Unknown error';

  @override
  String get pairingRetryButton => 'Retry';

  @override
  String get pairingBackButton => 'Back';

  @override
  String get remoteTabControl => 'Control';

  @override
  String get remoteTabTouchpad => 'Touchpad';

  @override
  String get remoteTabApps => 'Apps';

  @override
  String get remoteTouchpadRequiresWifi => 'Touchpad requires Wi‑Fi';

  @override
  String get remoteTouchpadRequiresWifiDescription =>
      'Connect your TV via Wi‑Fi to use the touchpad.';

  @override
  String get remoteTouchpadComingSoon => 'Touchpad coming soon (Phase 5)';

  @override
  String get remoteAppsRequiresWifi => 'Apps requires Wi‑Fi';

  @override
  String get remoteAppsRequiresWifiDescription =>
      'Connect your TV via Wi‑Fi to view and launch apps.';

  @override
  String get remoteAppsComingSoon => 'Apps coming soon (Phase 5)';

  @override
  String get remoteKeyboardTitle => 'Keyboard';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsComingSoon => 'Coming soon in Phase 5';

  @override
  String get irInfo =>
      'Infrared requires a phone with IR emitter. Works without network.';

  @override
  String get wifiInfo =>
      'Wi‑Fi requires phone and TV on the same local network. LG Connect Apps must be enabled on the TV.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get ok => 'OK';

  @override
  String get settingsControlSection => 'Control';

  @override
  String get settingsIrDiagnostics => 'Infrared diagnostics';

  @override
  String get settingsIrDiagnosticsSubtitle => 'Test each IR code with your TV';

  @override
  String get settingsNoIr => 'This phone has no infrared emitter';

  @override
  String get irDiagTitle => 'IR diagnostics';

  @override
  String get irDiagEmitter => 'IR emitter';

  @override
  String get irDiagYes => 'Yes';

  @override
  String get irDiagNo => 'No';

  @override
  String get irDiagFrequencies => 'Supported frequencies';

  @override
  String get irDiagCodes => 'LG codes';

  @override
  String get irDiagTest => 'Test';

  @override
  String get irDiagWorks => 'Works';

  @override
  String get irDiagFails => 'Does not work';

  @override
  String get irDiagSent => 'Signal sent';

  @override
  String get irDiagCustomTitle => 'Custom code';

  @override
  String get irDiagAddress => 'Address (hex)';

  @override
  String get irDiagCommand => 'Command (hex)';

  @override
  String get irDiagSend => 'Send';

  @override
  String get irDiagInvalidHex => 'Invalid hex value (00–FF)';

  @override
  String get irDiagOverride => 'Change code';

  @override
  String get irDiagOverrideSaved => 'Code saved';

  @override
  String get irDiagReset => 'Reset';

  @override
  String get irDiagSave => 'Save';

  @override
  String get irDiagCancel => 'Cancel';

  @override
  String get reasonRequiresWifi => 'Requires Wi‑Fi';

  @override
  String get reasonRequiresIr => 'Requires infrared';

  @override
  String get reasonRequiresWifiOrIr => 'Requires Wi‑Fi or infrared';

  @override
  String get reasonRequiresIrOrMac =>
      'Requires infrared or the TV MAC (Wake‑on‑LAN)';

  @override
  String get reasonRequiresMac => 'Requires the TV MAC (Wake‑on‑LAN)';

  @override
  String get statusAvailable => 'Active';

  @override
  String get statusConnecting => 'Connecting…';

  @override
  String get statusUnavailable => 'Unavailable';

  @override
  String get wifiRetry => 'Retry connection';

  @override
  String fallbackUsed(String channel) {
    return 'Sent via $channel (fallback)';
  }

  @override
  String get wolSent => 'Wake‑on‑LAN sent. Waiting for the TV…';

  @override
  String get powerOnSent => 'Turning the TV on…';

  @override
  String get failureTvNotReachable => 'Could not reach the TV';

  @override
  String get failureTimeout => 'The TV did not answer in time';

  @override
  String get failureNotPaired => 'The TV is not paired';

  @override
  String get failureIrNotSupported => 'This phone has no infrared';

  @override
  String get failureUnsupportedKey =>
      'This key is not available on that channel';

  @override
  String get failureUnexpected => 'Unexpected error';

  @override
  String get settingsTvSection => 'TV';

  @override
  String get settingsNoTv => 'No TV selected';

  @override
  String get settingsTvIp => 'IP';

  @override
  String get settingsTvMac => 'MAC (Wake‑on‑LAN)';

  @override
  String get settingsTvMacUnknown =>
      'No MAC: detected when Wi‑Fi connects, or type it';

  @override
  String get settingsTvMacHint => 'AA:BB:CC:DD:EE:FF';

  @override
  String get settingsTvMacInvalid => 'Invalid MAC';

  @override
  String get settingsTvMacHelp =>
      'To turn on over the network, enable on the TV: Settings → General → Devices → Turn on via Wi‑Fi (or Mobile TV On).';

  @override
  String get settingsTvMacClear => 'Clear';
}

// lib/features/remote_control/data/mappers/ssap_key_mapper.dart
// Maps RemoteKey to SSAP requests or pointer socket commands per table §7.2.

import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../../features/remote_control/domain/entities/remote_key.dart';

part 'ssap_key_mapper.freezed.dart';

/// Result of mapping a RemoteKey to a Wi‑Fi command.
@freezed
sealed class WifiCommand with _$WifiCommand {
  /// An SSAP request (uri + payload).
  const factory WifiCommand.request({
    required String uri,
    required Map<String, dynamic> payload,
  }) = WifiRequest;

  /// A pointer socket button name (ptr:NAME).
  const factory WifiCommand.pointerButton(String name) = WifiPointerButton;
}

/// Maps RemoteKey to Wi‑Fi commands based on table §7.2.
/// Keys with no Wi‑Fi command are reported as unsupported via Left.
class SsapKeyMapper {
  const SsapKeyMapper();

  /// Maps a [RemoteKey] to its Wi‑Fi command.
  /// Returns [WifiCommand] on success, or [String] error message for unsupported keys.
  Either<String, WifiCommand> map(RemoteKey key) {
    return key.when(
      // Power keys
      power: () => const Left('power: use PowerOff via Wi‑Fi, toggle via IR'),
      powerOn: () => const Left('powerOn: Wake-on-LAN (handled separately)'),
      powerOff: () => const Right(
        WifiCommand.request(uri: 'ssap://system/turnOff', payload: {}),
      ),

      // Volume & Channels
      volumeUp: () => const Right(
        WifiCommand.request(uri: 'ssap://audio/volumeUp', payload: {}),
      ),
      volumeDown: () => const Right(
        WifiCommand.request(uri: 'ssap://audio/volumeDown', payload: {}),
      ),
      mute: () =>
          // Mute toggles using current mute state - handled by channel
          const Right(
            WifiCommand.request(
              uri: 'ssap://audio/setMute',
              payload: {'mute': true},
            ),
          ),
      channelUp: () => const Right(
        WifiCommand.request(uri: 'ssap://tv/channelUp', payload: {}),
      ),
      channelDown: () => const Right(
        WifiCommand.request(uri: 'ssap://tv/channelDown', payload: {}),
      ),

      // Navigation (pointer socket)
      up: () => const Right(WifiCommand.pointerButton('UP')),
      down: () => const Right(WifiCommand.pointerButton('DOWN')),
      left: () => const Right(WifiCommand.pointerButton('LEFT')),
      right: () => const Right(WifiCommand.pointerButton('RIGHT')),
      ok: () => const Right(WifiCommand.pointerButton('ENTER')),
      back: () => const Right(WifiCommand.pointerButton('BACK')),
      home: () => const Right(WifiCommand.pointerButton('HOME')),
      exit: () => const Right(WifiCommand.pointerButton('EXIT')),
      settings: () => const Right(WifiCommand.pointerButton('MENU')),
      quickMenu: () => const Right(WifiCommand.pointerButton('QMENU')),
      info: () => const Right(WifiCommand.pointerButton('INFO')),
      guide: () => const Right(WifiCommand.pointerButton('GUIDE')),
      input: () => const Right(
        WifiCommand.request(uri: 'ssap://tv/getExternalInputList', payload: {}),
      ),
      subtitles: () => const Right(WifiCommand.pointerButton('CC')),

      // Digits (pointer socket)
      digit0: () => const Right(WifiCommand.pointerButton('0')),
      digit1: () => const Right(WifiCommand.pointerButton('1')),
      digit2: () => const Right(WifiCommand.pointerButton('2')),
      digit3: () => const Right(WifiCommand.pointerButton('3')),
      digit4: () => const Right(WifiCommand.pointerButton('4')),
      digit5: () => const Right(WifiCommand.pointerButton('5')),
      digit6: () => const Right(WifiCommand.pointerButton('6')),
      digit7: () => const Right(WifiCommand.pointerButton('7')),
      digit8: () => const Right(WifiCommand.pointerButton('8')),
      digit9: () => const Right(WifiCommand.pointerButton('9')),
      dash: () => const Right(WifiCommand.pointerButton('DASH')),

      // Media
      play: () => const Right(
        WifiCommand.request(uri: 'ssap://media.controls/play', payload: {}),
      ),
      pause: () => const Right(
        WifiCommand.request(uri: 'ssap://media.controls/pause', payload: {}),
      ),
      stop: () => const Right(
        WifiCommand.request(uri: 'ssap://media.controls/stop', payload: {}),
      ),
      rewind: () => const Right(
        WifiCommand.request(uri: 'ssap://media.controls/rewind', payload: {}),
      ),
      fastForward: () => const Right(
        WifiCommand.request(
          uri: 'ssap://media.controls/fastForward',
          payload: {},
        ),
      ),

      // Color keys (pointer socket)
      red: () => const Right(WifiCommand.pointerButton('RED')),
      green: () => const Right(WifiCommand.pointerButton('GREEN')),
      yellow: () => const Right(WifiCommand.pointerButton('YELLOW')),
      blue: () => const Right(WifiCommand.pointerButton('BLUE')),

      // Direct inputs
      hdmi1: () => const Right(
        WifiCommand.request(
          uri: 'ssap://tv/switchInput',
          payload: {'inputId': 'HDMI_1'},
        ),
      ),
      hdmi2: () => const Right(
        WifiCommand.request(
          uri: 'ssap://tv/switchInput',
          payload: {'inputId': 'HDMI_2'},
        ),
      ),
      hdmi3: () => const Right(
        WifiCommand.request(
          uri: 'ssap://tv/switchInput',
          payload: {'inputId': 'HDMI_3'},
        ),
      ),
      liveTv: () => const Right(
        WifiCommand.request(
          uri: 'ssap://system.launcher/launch',
          payload: {'id': 'com.webos.app.livetv'},
        ),
      ),

      // App shortcuts
      netflix: () => const Right(
        WifiCommand.request(
          uri: 'ssap://system.launcher/launch',
          payload: {'id': 'netflix'},
        ),
      ),
      primeVideo: () => const Right(
        WifiCommand.request(
          uri: 'ssap://system.launcher/launch',
          payload: {'id': 'amazon'},
        ),
      ),
      youtube: () => const Right(
        WifiCommand.request(
          uri: 'ssap://system.launcher/launch',
          payload: {'id': 'youtube.leanback.v4'},
        ),
      ),
    );
  }

  /// Returns the mute toggle payload based on current mute state.
  Map<String, dynamic> mutePayload(bool currentMute) {
    return {'mute': !currentMute};
  }
}

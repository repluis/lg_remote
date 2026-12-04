// lib/features/remote_control/domain/entities/remote_key.dart
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../../core/error/failures.dart';

part 'remote_key.freezed.dart';

/// All remote keys supported by the app, matching table §7.2 of the specification.
/// Each key has an IR command code (where applicable) and a Wi‑Fi command (where applicable).
@freezed
sealed class RemoteKey with _$RemoteKey {
  // Power
  const factory RemoteKey.power() = _Power; // Toggle power (IR 0x08)
  const factory RemoteKey.powerOn() = _PowerOn; // Internal: IR 0xC4, WoL
  const factory RemoteKey.powerOff() =
      _PowerOff; // Internal: IR 0xC5, Wi‑Fi turnOff

  // Volume & Channels
  const factory RemoteKey.volumeUp() = _VolumeUp;
  const factory RemoteKey.volumeDown() = _VolumeDown;
  const factory RemoteKey.mute() = _Mute;
  const factory RemoteKey.channelUp() = _ChannelUp;
  const factory RemoteKey.channelDown() = _ChannelDown;

  // Navigation
  const factory RemoteKey.up() = _Up;
  const factory RemoteKey.down() = _Down;
  const factory RemoteKey.left() = _Left;
  const factory RemoteKey.right() = _Right;
  const factory RemoteKey.ok() = _Ok;
  const factory RemoteKey.back() = _Back;
  const factory RemoteKey.home() = _Home;
  const factory RemoteKey.exit() = _Exit;
  const factory RemoteKey.settings() = _Settings;
  const factory RemoteKey.quickMenu() = _QuickMenu;
  const factory RemoteKey.info() = _Info;
  const factory RemoteKey.guide() = _Guide;
  const factory RemoteKey.input() = _Input;
  const factory RemoteKey.subtitles() = _Subtitles;

  // Digits
  const factory RemoteKey.digit0() = _Digit0;
  const factory RemoteKey.digit1() = _Digit1;
  const factory RemoteKey.digit2() = _Digit2;
  const factory RemoteKey.digit3() = _Digit3;
  const factory RemoteKey.digit4() = _Digit4;
  const factory RemoteKey.digit5() = _Digit5;
  const factory RemoteKey.digit6() = _Digit6;
  const factory RemoteKey.digit7() = _Digit7;
  const factory RemoteKey.digit8() = _Digit8;
  const factory RemoteKey.digit9() = _Digit9;
  const factory RemoteKey.dash() = _Dash;

  // Media
  const factory RemoteKey.play() = _Play;
  const factory RemoteKey.pause() = _Pause;
  const factory RemoteKey.stop() = _Stop;
  const factory RemoteKey.rewind() = _Rewind;
  const factory RemoteKey.fastForward() = _FastForward;

  // Color keys
  const factory RemoteKey.red() = _Red;
  const factory RemoteKey.green() = _Green;
  const factory RemoteKey.yellow() = _Yellow;
  const factory RemoteKey.blue() = _Blue;

  // Direct inputs
  const factory RemoteKey.hdmi1() = _Hdmi1;
  const factory RemoteKey.hdmi2() = _Hdmi2;
  const factory RemoteKey.hdmi3() = _Hdmi3;
  const factory RemoteKey.liveTv() = _LiveTv;

  // App shortcuts
  const factory RemoteKey.netflix() = _Netflix;
  const factory RemoteKey.primeVideo() = _PrimeVideo;
  const factory RemoteKey.youtube() = _YouTube;
}

/// Extension for RemoteKey to get IR command codes and Wi‑Fi support info.
extension RemoteKeyExt on RemoteKey {
  /// Returns the IR command byte (0x00–0xFF) for this key, or null if no IR code exists.
  int? get irCommand {
    return when(
      power: () => 0x08,
      powerOn: () => 0xC4,
      powerOff: () => 0xC5,
      volumeUp: () => 0x02,
      volumeDown: () => 0x03,
      mute: () => 0x09,
      channelUp: () => 0x00,
      channelDown: () => 0x01,
      up: () => 0x40,
      down: () => 0x41,
      left: () => 0x07,
      right: () => 0x06,
      ok: () => 0x44,
      back: () => 0x28,
      home: () => 0x7C,
      exit: () => 0x5B,
      settings: () => 0x43,
      quickMenu: () => 0x45,
      info: () => 0xAA,
      guide: () => 0xAB,
      input: () => 0x0B,
      subtitles: () => 0x39,
      digit0: () => 0x10,
      digit1: () => 0x11,
      digit2: () => 0x12,
      digit3: () => 0x13,
      digit4: () => 0x14,
      digit5: () => 0x15,
      digit6: () => 0x16,
      digit7: () => 0x17,
      digit8: () => 0x18,
      digit9: () => 0x19,
      dash: () => 0x4C,
      play: () => 0xB0,
      pause: () => 0xBA,
      stop: () => 0xB1,
      rewind: () => 0x8F,
      fastForward: () => 0x8E,
      red: () => 0x72,
      green: () => 0x71,
      yellow: () => 0x63,
      blue: () => 0x61,
      hdmi1: () => 0xCE,
      hdmi2: () => 0xCC,
      hdmi3: () => 0xE9,
      liveTv: () => 0xD6,
      netflix: () => 0x56,
      primeVideo: () => 0x5C,
      youtube: () => null, // YouTube is Wi‑Fi only
    );
  }

  /// Returns true if this key has an IR command code.
  bool get hasIrSupport => irCommand != null;

  /// Returns the preferred channel for this key based on table §7.2 "Preferido" column.
  ChannelKind get preferredChannel {
    // YouTube is Wi‑Fi only
    if (this == const RemoteKey.youtube()) return ChannelKind.wifi;

    // Power keys have special handling in CommandRoutingPolicy
    if (this == const RemoteKey.power() ||
        this == const RemoteKey.powerOn() ||
        this == const RemoteKey.powerOff()) {
      if (this == const RemoteKey.powerOn()) return ChannelKind.ir;
      if (this == const RemoteKey.powerOff()) return ChannelKind.wifi;
    }

    // All other keys with Wi‑Fi support prefer Wi‑Fi per table §7.2
    return ChannelKind.wifi;
  }

  /// Returns true if this key has Wi‑Fi support (all except YouTube have both, YouTube only Wi‑Fi).
  bool get hasWifiSupport => true; // All keys in the table have Wi‑Fi support

  /// Returns a human-readable label for the key (for UI/tooltips).
  String get label {
    return when(
      power: () => 'Power',
      powerOn: () => 'Power On',
      powerOff: () => 'Power Off',
      volumeUp: () => 'Volume Up',
      volumeDown: () => 'Volume Down',
      mute: () => 'Mute',
      channelUp: () => 'Channel Up',
      channelDown: () => 'Channel Down',
      up: () => 'Up',
      down: () => 'Down',
      left: () => 'Left',
      right: () => 'Right',
      ok: () => 'OK',
      back: () => 'Back',
      home: () => 'Home',
      exit: () => 'Exit',
      settings: () => 'Settings',
      quickMenu: () => 'Quick Menu',
      info: () => 'Info',
      guide: () => 'Guide',
      input: () => 'Input',
      subtitles: () => 'Subtitles',
      digit0: () => '0',
      digit1: () => '1',
      digit2: () => '2',
      digit3: () => '3',
      digit4: () => '4',
      digit5: () => '5',
      digit6: () => '6',
      digit7: () => '7',
      digit8: () => '8',
      digit9: () => '9',
      dash: () => '-',
      play: () => 'Play',
      pause: () => 'Pause',
      stop: () => 'Stop',
      rewind: () => 'Rewind',
      fastForward: () => 'Fast Forward',
      red: () => 'Red',
      green: () => 'Green',
      yellow: () => 'Yellow',
      blue: () => 'Blue',
      hdmi1: () => 'HDMI 1',
      hdmi2: () => 'HDMI 2',
      hdmi3: () => 'HDMI 3',
      liveTv: () => 'Live TV',
      netflix: () => 'Netflix',
      primeVideo: () => 'Prime Video',
      youtube: () => 'YouTube',
    );
  }

  /// Returns the Material icon code point for this key (for UI).
  @Deprecated('Use icon instead')
  int? get iconCodePoint {
    return when(
      power: () => 0xe336, // power_settings_new
      volumeUp: () => 0xe03b, // add
      volumeDown: () => 0xe15b, // remove
      mute: () => 0xe04f, // volume_off
      channelUp: () => 0xe316, // keyboard_arrow_up
      channelDown: () => 0xe317, // keyboard_arrow_down
      up: () => 0xe316,
      down: () => 0xe317,
      left: () => 0xe314, // keyboard_arrow_left
      right: () => 0xe315, // keyboard_arrow_right
      ok: () => null, // text only
      back: () => 0xe5c4, // arrow_back
      home: () => 0xe88a, // home
      exit: () => 0xe5cd, // close
      settings: () => 0xe8b8, // settings
      quickMenu: () => 0xe3e0, // tune
      info: () => 0xe88e, // info_outline
      guide: () => 0xe06b, // list_alt
      input: () => 0xe8b2, // input
      subtitles: () => 0xe04c, // closed_caption
      play: () => 0xe037, // play_arrow
      pause: () => 0xe034, // pause
      stop: () => 0xe047, // stop
      rewind: () => 0xe03d, // fast_rewind
      fastForward: () => 0xe03f, // fast_forward
      red: () => null, // custom colored circle
      green: () => null,
      yellow: () => null,
      blue: () => null,
      hdmi1: () => 0xe1d5, // settings_input_hdmi
      hdmi2: () => 0xe1d5,
      hdmi3: () => 0xe1d5,
      liveTv: () => 0xe639, // live_tv
      netflix: () => null, // logo
      primeVideo: () => null, // logo
      youtube: () => null, // logo
      powerOn: () => null,
      powerOff: () => null,
      digit0: () => null,
      digit1: () => null,
      digit2: () => null,
      digit3: () => null,
      digit4: () => null,
      digit5: () => null,
      digit6: () => null,
      digit7: () => null,
      digit8: () => null,
      digit9: () => null,
      dash: () => null,
    );
  }

  /// Returns the Material icon for this key (for UI).
  IconData? get icon {
    return when(
      power: () => Icons.power_settings_new,
      volumeUp: () => Icons.add,
      volumeDown: () => Icons.remove,
      mute: () => Icons.volume_off,
      channelUp: () => Icons.keyboard_arrow_up,
      channelDown: () => Icons.keyboard_arrow_down,
      up: () => Icons.keyboard_arrow_up,
      down: () => Icons.keyboard_arrow_down,
      left: () => Icons.keyboard_arrow_left,
      right: () => Icons.keyboard_arrow_right,
      ok: () => null, // text only
      back: () => Icons.arrow_back,
      home: () => Icons.home,
      exit: () => Icons.close,
      settings: () => Icons.settings,
      quickMenu: () => Icons.tune,
      info: () => Icons.info_outline,
      guide: () => Icons.list_alt,
      input: () => Icons.input,
      subtitles: () => Icons.closed_caption,
      play: () => Icons.play_arrow,
      pause: () => Icons.pause,
      stop: () => Icons.stop,
      rewind: () => Icons.fast_rewind,
      fastForward: () => Icons.fast_forward,
      red: () => null, // custom colored circle
      green: () => null,
      yellow: () => null,
      blue: () => null,
      hdmi1: () => Icons.settings_input_hdmi,
      hdmi2: () => Icons.settings_input_hdmi,
      hdmi3: () => Icons.settings_input_hdmi,
      liveTv: () => Icons.live_tv,
      netflix: () => null, // logo
      primeVideo: () => null, // logo
      youtube: () => null, // logo
      powerOn: () => null,
      powerOff: () => null,
      digit0: () => null,
      digit1: () => null,
      digit2: () => null,
      digit3: () => null,
      digit4: () => null,
      digit5: () => null,
      digit6: () => null,
      digit7: () => null,
      digit8: () => null,
      digit9: () => null,
      dash: () => null,
    );
  }
}

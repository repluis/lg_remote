// lib/core/platform/channels.dart
import 'package:flutter/services.dart';

/// Method channel for IR communication with Android native code.
const MethodChannel irMethodChannel = MethodChannel('lg_remote/ir');

/// Method names for the IR channel.
class IrMethod {
  static const String hasIrEmitter = 'hasIrEmitter';
  static const String getCarrierFrequencies = 'getCarrierFrequencies';
  static const String transmit = 'transmit';
  static const String acquireMulticastLock = 'acquireMulticastLock';
  static const String releaseMulticastLock = 'releaseMulticastLock';
  static const String setKeepScreenOn = 'setKeepScreenOn';
}

/// Error codes from the IR platform.
class IrErrorCode {
  static const String noIrEmitter = 'NO_IR_EMITTER';
  static const String invalidPattern = 'INVALID_PATTERN';
  static const String transmitFailed = 'TRANSMIT_FAILED';
}

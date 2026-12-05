// lib/features/remote_control/data/datasources/ir_platform_datasource.dart
// Wraps the `lg_remote/ir` MethodChannel and maps platform errors to typed
// exceptions (§8.3).

import 'package:flutter/services.dart';

import '../../../../core/error/exceptions.dart';

/// Platform data source for IR transmission via the `lg_remote/ir` channel.
class IrPlatformDataSource {
  IrPlatformDataSource(this._channel);

  final MethodChannel _channel;
  bool? _hasEmitter;

  /// Whether the device has an IR emitter (cached after the first call).
  ///
  /// Returns false when the native plugin is missing (iOS, desktop, tests).
  Future<bool> hasIrEmitter() async {
    final cached = _hasEmitter;
    if (cached != null) return cached;
    try {
      final result = await _channel.invokeMethod<bool>('hasIrEmitter');
      return _hasEmitter = result ?? false;
    } on MissingPluginException {
      return _hasEmitter = false;
    } on PlatformException {
      return _hasEmitter = false;
    }
  }

  /// Carrier frequency ranges supported by the IR emitter (empty if none).
  Future<List<Map<String, int>>> getCarrierFrequencies() async {
    try {
      final result = await _channel.invokeMethod<List<dynamic>>(
        'getCarrierFrequencies',
      );
      return (result ?? const [])
          .map((e) => Map<String, int>.from(e as Map<dynamic, dynamic>))
          .toList();
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  /// Transmits an IR pattern at [frequency] Hz.
  ///
  /// [pattern] is an alternating ON/OFF microsecond list starting with ON.
  Future<void> transmit({
    required int frequency,
    required List<int> pattern,
  }) async {
    try {
      await _channel.invokeMethod<void>('transmit', <String, dynamic>{
        'frequency': frequency,
        'pattern': pattern,
      });
    } on MissingPluginException {
      throw const IrNotSupportedException();
    } on PlatformException catch (e) {
      switch (e.code) {
        case 'NO_IR_EMITTER':
          throw const IrNotSupportedException();
        case 'INVALID_PATTERN':
          throw const IrInvalidPatternException();
        default:
          throw IrTransmitFailedException(
            message: e.message ?? 'IR transmit failed',
          );
      }
    }
  }
}

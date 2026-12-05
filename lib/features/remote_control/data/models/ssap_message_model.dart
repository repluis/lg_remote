// lib/features/remote_control/data/models/ssap_message_model.dart
// SSAP message models for webOS communication.
// Uses freezed + json_serializable for immutable DTOs.

import 'package:freezed_annotation/freezed_annotation.dart';

part 'ssap_message_model.freezed.dart';

/// Base class for all SSAP messages.
@freezed
sealed class SsapMessage with _$SsapMessage {
  /// A request message sent to the TV.
  const factory SsapMessage.request({
    required String id,
    required String uri,
    @Default({}) Map<String, dynamic> payload,
  }) = SsapRequest;

  /// A subscribe message for real-time updates.
  const factory SsapMessage.subscribe({
    required String id,
    required String uri,
  }) = SsapSubscribe;

  /// A register message for pairing.
  const factory SsapMessage.register({
    @Default('register_0') String id,
    @Default(false) bool forcePairing,
    @Default('PROMPT') String pairingType,
    String? clientKey,
    required Map<String, Object> manifest,
  }) = SsapRegister;

  /// A response message from the TV.
  const factory SsapMessage.response({
    required String id,
    required Map<String, dynamic> payload,
  }) = SsapResponse;

  /// A registered message (successful pairing).
  const factory SsapMessage.registered({
    required String id,
    required String clientKey,
  }) = SsapRegistered;

  /// An error message from the TV.
  const factory SsapMessage.error({
    required String id,
    required String errorCode,
    required String errorText,
  }) = SsapError;
}

/// Pairing state during registration.
enum PairingState {
  /// Connecting to the TV.
  connecting,

  /// Waiting for user to accept on TV (PROMPT received).
  waitingUser,

  /// Successfully paired, client key available.
  registered,

  /// Pairing rejected by user.
  rejected,

  /// Pairing timed out (60s).
  timeout,

  /// Connection or other error.
  error,
}

/// Result of a pairing attempt.
@freezed
sealed class PairingResult with _$PairingResult {
  const factory PairingResult.connecting() = _PairingConnecting;
  const factory PairingResult.waitingUser() = _PairingWaitingUser;
  const factory PairingResult.registered(String clientKey) = _PairingRegistered;
  const factory PairingResult.rejected() = _PairingRejected;
  const factory PairingResult.timeout() = _PairingTimeout;
  const factory PairingResult.error(String message) = _PairingError;
}

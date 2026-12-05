// lib/core/error/exceptions.dart
import '../error/failures.dart';

/// Base exception for all data layer exceptions.
abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when a channel times out.
class TimeoutException extends AppException {
  final ChannelKind channel;
  const TimeoutException(this.channel, {String message = 'Channel timeout'})
    : super(message);
}

/// Thrown when the TV is not reachable.
class TvNotReachableException extends AppException {
  const TvNotReachableException({String message = 'TV not reachable'})
    : super(message);
}

/// Thrown when IR is not supported on the device.
class IrNotSupportedException extends AppException {
  const IrNotSupportedException({
    String message = 'IR not supported on this device',
  }) : super(message);
}

/// Thrown when a key is not supported by a channel.
class UnsupportedKeyException extends AppException {
  final String keyName;
  final ChannelKind channel;
  const UnsupportedKeyException(
    this.keyName,
    this.channel, {
    String message = 'Key not supported',
  }) : super(message);
}

/// Thrown when pairing is rejected by the TV.
class TvRejectedPairingException extends AppException {
  const TvRejectedPairingException({String message = 'TV rejected pairing'})
    : super(message);
}

/// Thrown when the TV rejects a request (returnValue: false).
class TvRejectedException extends AppException {
  const TvRejectedException(super.message);
}

/// Thrown when the device is not paired.
class NotPairedException extends AppException {
  const NotPairedException({String message = 'Device not paired'})
    : super(message);
}

/// Thrown when a request times out (1500ms).
class RequestTimeoutException extends AppException {
  const RequestTimeoutException({String message = 'Request timeout'})
    : super(message);
}

/// Thrown when input validation fails.
class InvalidInputException extends AppException {
  const InvalidInputException(super.message);
}

/// Thrown when a duplicate item is detected.
class DuplicateException extends AppException {
  const DuplicateException(super.message);
}

/// Thrown when a requested item is not found.
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// Thrown when an IR pattern is invalid (empty or too long).
class IrInvalidPatternException extends AppException {
  const IrInvalidPatternException({String message = 'Invalid IR pattern'})
    : super(message);
}

/// Thrown when IR transmission fails.
class IrTransmitFailedException extends AppException {
  const IrTransmitFailedException({String message = 'IR transmit failed'})
    : super(message);
}

/// Thrown for unexpected errors.
class UnexpectedException extends AppException {
  const UnexpectedException(super.message);
}

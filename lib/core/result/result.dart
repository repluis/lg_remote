// lib/core/result/result.dart
import 'package:fpdart/fpdart.dart';

import '../error/failures.dart';

/// Type alias for the result of a use case or repository operation.
/// Success contains the value, Failure contains the error.
typedef Result<T> = Either<Failure, T>;

/// Convenience extension for Result.
extension ResultX<T> on Result<T> {
  /// Returns true if the result is a success.
  bool get isSuccess => isRight();

  /// Returns true if the result is a failure.
  bool get isFailure => isLeft();

  /// Returns the value if success, throws if failure.
  T getOrThrow() => getOrElse((failure) => throw FailureException(failure));

  /// Returns the failure if failure, throws if success.
  Failure getFailureOrThrow() => fold(
    (f) => f,
    (_) => throw StateError('Result is success, not a failure'),
  );

  /// Maps the success value.
  Result<U> map<U>(U Function(T value) fn) =>
      fold((left) => Left(left), (right) => Right(fn(right)));

  /// Flat maps the success value.
  Result<U> flatMap<U>(Result<U> Function(T value) fn) =>
      fold((left) => Left(left), (right) => fn(right));
}

/// Exception wrapper for Failure to allow throwing in getOrThrow.
class FailureException implements Exception {
  final Failure failure;
  const FailureException(this.failure);

  @override
  String toString() => 'FailureException: $failure';
}

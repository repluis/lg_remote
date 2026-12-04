// lib/core/usecase/usecase.dart
import '../result/result.dart';

/// Base class for all use cases.
/// A use case represents a single business action.
///
/// Type parameters:
/// - [T]: The success return type.
/// - [P]: The parameter type (use [NoParams] if no parameters needed).
abstract class UseCase<T, P> {
  /// Executes the use case with the given parameters.
  Future<Result<T>> call(P params);

  /// Convenience method to call with no parameters.
  Future<Result<T>> callNoParams() => call(const NoParams() as P);
}

/// Marker class for use cases that don't require parameters.
class NoParams {
  const NoParams();
}

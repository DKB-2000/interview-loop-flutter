// Adapted from the Flutter architecture guide's Result pattern
// (https://docs.flutter.dev/app-architecture/design-patterns/result,
// Compass sample app).

/// The outcome of an operation that can fail: [Ok] with a value or [Error]
/// with an [Exception]. Consume it with an exhaustive `switch`.
sealed class Result<T> {
  const Result();

  /// Creates a successful result.
  const factory Result.ok(T value) = Ok._;

  /// Creates a failed result.
  const factory Result.error(Exception error) = Error._;
}

/// A successful [Result].
final class Ok<T> extends Result<T> {
  const Ok._(this.value);

  final T value;

  @override
  String toString() => 'Result<$T>.ok($value)';
}

/// A failed [Result].
final class Error<T> extends Result<T> {
  const Error._(this.error);

  final Exception error;

  @override
  String toString() => 'Result<$T>.error($error)';
}

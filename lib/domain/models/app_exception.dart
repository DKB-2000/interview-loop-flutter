/// Typed failures returned (inside `Result.error`) by repositories.
///
/// Views map these to the copy in the design handoff. The backend's
/// ProblemDetail `detail` text is kept for logging only and is never shown.
sealed class AppException implements Exception {
  const AppException([this.debugMessage]);

  /// Developer-facing detail (e.g. ProblemDetail `detail`). Not for UI.
  final String? debugMessage;

  @override
  String toString() => '$runtimeType(${debugMessage ?? ''})';
}

/// The server could not be reached (no connection, timeout, DNS ...).
final class NetworkException extends AppException {
  const NetworkException([super.debugMessage]);
}

/// HTTP 400. [fieldErrors] holds ProblemDetail `errors` (field → Korean
/// message) for validation failures; it is empty for bad JSON or query params.
final class ValidationException extends AppException {
  const ValidationException({this.fieldErrors = const {}, String? debugMessage})
    : super(debugMessage);

  final Map<String, String> fieldErrors;
}

/// HTTP 401. From login: wrong email or password. From any other call: there
/// is no session, or it has ended.
final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.debugMessage]);
}

/// HTTP 404.
final class NotFoundException extends AppException {
  const NotFoundException([super.debugMessage]);
}

/// HTTP 409, e.g. changing the stage after the result is final.
final class ConflictException extends AppException {
  const ConflictException([super.debugMessage]);
}

/// Any other non-2xx status (5xx, unexpected 4xx).
final class ServerException extends AppException {
  const ServerException({required this.statusCode, String? debugMessage})
    : super(debugMessage);

  final int statusCode;
}

/// The response body could not be parsed into the expected model.
final class UnexpectedResponseException extends AppException {
  const UnexpectedResponseException([super.debugMessage]);
}

/// Errors that repositories are allowed to throw.
///
/// Repositories translate backend-specific errors (HTTP, SDK, database) into
/// one of these types, so screens never depend on a particular backend.
/// The class is `sealed`, so a `switch` over it must handle every type.
sealed class AppException implements Exception {
  const AppException([this.debugMessage]);

  /// Technical detail for logs and debugging. Never shown to users.
  final String? debugMessage;

  @override
  String toString() =>
      debugMessage == null ? '$runtimeType' : '$runtimeType: $debugMessage';
}

/// The phone could not reach the internet.
final class NoConnectionException extends AppException {
  const NoConnectionException([super.debugMessage]);
}

/// The server did not respond in time.
///
/// Named to avoid clashing with `TimeoutException` from `dart:async`.
final class RequestTimeoutException extends AppException {
  const RequestTimeoutException([super.debugMessage]);
}

/// The server reported an internal problem.
final class ServerException extends AppException {
  const ServerException([super.debugMessage]);
}

/// The user's login is missing, expired or not allowed to do this.
final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.debugMessage]);
}

/// The requested item does not exist (any more).
final class NotFoundException extends AppException {
  const NotFoundException([super.debugMessage]);
}

/// The submitted data was not accepted.
final class ValidationException extends AppException {
  const ValidationException([super.debugMessage]);
}

/// Any other failure.
final class UnknownAppException extends AppException {
  const UnknownAppException([super.debugMessage]);
}

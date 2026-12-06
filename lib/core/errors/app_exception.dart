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

/// Why a sign-in, registration or password action was refused.
enum AuthFailureReason {
  /// Email or password is wrong.
  invalidCredentials,

  /// The account exists but its email address is not confirmed yet.
  emailNotConfirmed,

  /// An account with this email already exists.
  emailAlreadyRegistered,

  /// The server rejected the password as too weak.
  weakPassword,

  /// Too many attempts or emails in a short time.
  rateLimited,

  /// The new password equals the current one.
  samePassword,

  /// An email link expired, was already used or was opened on another phone.
  linkInvalid,

  /// The server does not accept new registrations.
  signupDisabled,
}

/// An authentication request was understood but refused.
final class AuthFailureException extends AppException {
  const AuthFailureException(this.reason, [super.debugMessage]);

  final AuthFailureReason reason;
}

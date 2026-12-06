import '../../l10n/app_localizations.dart';
import 'app_exception.dart';

/// Returns a plain-language message for [error] in the user's language.
///
/// Errors that are not an [AppException] get the generic message, so
/// technical text never reaches users.
String errorMessage(AppLocalizations l10n, Object error) {
  if (error is! AppException) return l10n.errorUnknown;
  return switch (error) {
    NoConnectionException() => l10n.errorNoConnection,
    RequestTimeoutException() => l10n.errorTimeout,
    ServerException() => l10n.errorServer,
    UnauthorizedException() => l10n.errorUnauthorized,
    NotFoundException() => l10n.errorNotFound,
    ValidationException() => l10n.errorValidation,
    UnknownAppException() => l10n.errorUnknown,
    AuthFailureException(:final reason) => _authMessage(l10n, reason),
  };
}

String _authMessage(AppLocalizations l10n, AuthFailureReason reason) {
  return switch (reason) {
    AuthFailureReason.invalidCredentials => l10n.authErrorInvalidCredentials,
    AuthFailureReason.emailNotConfirmed => l10n.authErrorEmailNotConfirmed,
    AuthFailureReason.emailAlreadyRegistered => l10n.authErrorEmailInUse,
    AuthFailureReason.weakPassword => l10n.authErrorWeakPassword,
    AuthFailureReason.rateLimited => l10n.authErrorRateLimited,
    AuthFailureReason.samePassword => l10n.authErrorSamePassword,
    AuthFailureReason.linkInvalid => l10n.authErrorLinkInvalid,
    AuthFailureReason.signupDisabled => l10n.authErrorSignupDisabled,
  };
}

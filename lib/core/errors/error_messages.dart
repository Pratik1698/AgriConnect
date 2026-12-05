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
  };
}

import '../../../l10n/app_localizations.dart';
import '../domain/auth_validators.dart';

/// The message for an auth form [issue], or null when there is none.
String? authIssueMessage(AppLocalizations l10n, AuthInputIssue? issue) {
  return switch (issue) {
    null => null,
    AuthInputIssue.emailRequired => l10n.validationEmailRequired,
    AuthInputIssue.emailInvalid => l10n.validationEmailInvalid,
    AuthInputIssue.passwordRequired => l10n.validationPasswordRequired,
    AuthInputIssue.passwordWeak => l10n.validationPasswordWeak,
    AuthInputIssue.passwordMismatch => l10n.validationPasswordMismatch,
  };
}

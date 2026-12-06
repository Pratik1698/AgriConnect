/// Problems found in auth form input. Screens turn them into messages in the
/// user's language.
enum AuthInputIssue {
  emailRequired,
  emailInvalid,
  passwordRequired,
  passwordWeak,
  passwordMismatch,
}

/// The shortest password accepted for new passwords.
const int minPasswordLength = 8;

/// Supabase rejects passwords longer than 72 bytes.
const int maxPasswordBytes = 72;

/// Longest email address allowed by the email standards.
const int maxEmailLength = 254;

final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final RegExp _letter = RegExp(r'\p{L}', unicode: true);
final RegExp _digit = RegExp(r'[0-9]');

/// Normalises an email before sending it: surrounding spaces removed and
/// lower-cased (Supabase compares emails case-insensitively).
String normalizeEmail(String input) => input.trim().toLowerCase();

AuthInputIssue? validateEmail(String? input) {
  final email = normalizeEmail(input ?? '');
  if (email.isEmpty) return AuthInputIssue.emailRequired;
  if (email.length > maxEmailLength || !_emailPattern.hasMatch(email)) {
    return AuthInputIssue.emailInvalid;
  }
  return null;
}

/// For the login form: any non-empty password may be tried.
AuthInputIssue? validateExistingPassword(String? input) {
  if (input == null || input.isEmpty) return AuthInputIssue.passwordRequired;
  return null;
}

/// For new passwords: at least [minPasswordLength] characters with a letter
/// and a digit, and at most [maxPasswordBytes] bytes.
AuthInputIssue? validateNewPassword(String? input) {
  if (input == null || input.isEmpty) return AuthInputIssue.passwordRequired;
  if (input.runes.length < minPasswordLength ||
      _utf8Length(input) > maxPasswordBytes ||
      !_letter.hasMatch(input) ||
      !_digit.hasMatch(input)) {
    return AuthInputIssue.passwordWeak;
  }
  return null;
}

AuthInputIssue? validatePasswordConfirmation(String? password, String? again) {
  if (again == null || again.isEmpty) return AuthInputIssue.passwordRequired;
  if (password != again) return AuthInputIssue.passwordMismatch;
  return null;
}

int _utf8Length(String value) {
  var bytes = 0;
  for (final rune in value.runes) {
    bytes += rune < 0x80
        ? 1
        : rune < 0x800
        ? 2
        : rune < 0x10000
        ? 3
        : 4;
  }
  return bytes;
}

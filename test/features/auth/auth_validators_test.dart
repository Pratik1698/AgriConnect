import 'package:agriconnect/features/auth/domain/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateEmail', () {
    test('accepts normal addresses, ignoring spaces and case', () {
      expect(validateEmail('farmer@example.com'), isNull);
      expect(validateEmail('  Farmer.Name+1@Example.CO.IN  '), isNull);
    });

    test('requires a value', () {
      expect(validateEmail(null), AuthInputIssue.emailRequired);
      expect(validateEmail('   '), AuthInputIssue.emailRequired);
    });

    test('rejects invalid addresses', () {
      for (final value in [
        'farmer',
        'farmer@',
        '@example.com',
        'farmer@example',
        'far mer@example.com',
        'a@b@example.com',
        '${'a' * 250}@example.com',
      ]) {
        expect(
          validateEmail(value),
          AuthInputIssue.emailInvalid,
          reason: value,
        );
      }
    });

    test('normalizeEmail trims and lower-cases', () {
      expect(normalizeEmail('  Farmer@Example.COM '), 'farmer@example.com');
    });
  });

  group('validateExistingPassword', () {
    test('accepts any non-empty password (old accounts may be shorter)', () {
      expect(validateExistingPassword('abc'), isNull);
    });

    test('requires a value', () {
      expect(validateExistingPassword(''), AuthInputIssue.passwordRequired);
      expect(validateExistingPassword(null), AuthInputIssue.passwordRequired);
    });
  });

  group('validateNewPassword', () {
    test('accepts 8+ characters with a letter and a digit', () {
      expect(validateNewPassword('shetkari1'), isNull);
      expect(validateNewPassword('शेतकरी2026'), isNull);
    });

    test('rejects weak passwords', () {
      for (final value in ['short1a', 'onlyletters', '1234567890']) {
        expect(
          validateNewPassword(value),
          AuthInputIssue.passwordWeak,
          reason: value,
        );
      }
    });

    test('rejects passwords over 72 bytes (Supabase limit)', () {
      expect(validateNewPassword('a1${'b' * 70}'), isNull);
      expect(validateNewPassword('a1${'b' * 71}'), AuthInputIssue.passwordWeak);
      // Devanagari letters take 3 bytes each: 24 letters + 1 digit = 73.
      expect(validateNewPassword('${'क' * 24}1'), AuthInputIssue.passwordWeak);
    });

    test('requires a value', () {
      expect(validateNewPassword(''), AuthInputIssue.passwordRequired);
    });
  });

  group('validatePasswordConfirmation', () {
    test('must match', () {
      expect(validatePasswordConfirmation('abc12345', 'abc12345'), isNull);
      expect(
        validatePasswordConfirmation('abc12345', 'abc12346'),
        AuthInputIssue.passwordMismatch,
      );
      expect(
        validatePasswordConfirmation('abc12345', ''),
        AuthInputIssue.passwordRequired,
      );
    });
  });
}

import 'package:agriconnect/features/account/domain/account.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRole', () {
    test('database codes', () {
      expect(AppRole.farmer.code, 'farmer');
      expect(AppRole.serviceProvider.code, 'service_provider');
      expect(AppRole.fromCode('service_provider'), AppRole.serviceProvider);
    });

    test('unknown codes are ignored, not guessed', () {
      expect(AppRole.fromCode('admin'), isNull);
      expect(AppRole.fromCode(null), isNull);
      expect(AppRole.fromCode('Farmer'), isNull);
    });
  });

  group('UserProfile.fromRow', () {
    test('reads a complete row', () {
      final profile = UserProfile.fromRow({
        'id': 'u1',
        'display_name': 'रमेश पाटील',
        'district': 'kolhapur',
        'preferred_language': 'mr',
        'created_at': '2026-12-06T00:00:00Z',
      });
      expect(profile.displayName, 'रमेश पाटील');
      expect(profile.district, District.kolhapur);
      expect(profile.preferredLanguage, AppLanguage.mr);
      expect(profile.isComplete, isTrue);
    });

    test('an empty profile (fresh registration) is incomplete', () {
      final profile = UserProfile.fromRow({'id': 'u1'});
      expect(profile.isComplete, isFalse);
    });

    test('unknown values count as unset', () {
      final profile = UserProfile.fromRow({
        'id': 'u1',
        'display_name': '   ',
        'district': 'mumbai',
        'preferred_language': 'hi',
      });
      expect(profile.displayName, isNull);
      expect(profile.district, isNull);
      expect(profile.preferredLanguage, isNull);
    });

    test('a row without id is rejected', () {
      expect(() => UserProfile.fromRow({}), throwsFormatException);
    });
  });

  group('display name', () {
    test('normalised: trimmed, single spaces', () {
      expect(normalizeDisplayName('  Ramesh   Patil '), 'Ramesh Patil');
    });

    // Regression: the database rejects control characters in names.
    test('line breaks become spaces, other control characters are removed', () {
      expect(normalizeDisplayName('Ramesh\nPatil\t'), 'Ramesh Patil');
      expect(normalizeDisplayName('Ra\u0007mesh\u001B[31m'), 'Ramesh[31m');
      expect(normalizeDisplayName('\u0085Sita\u007F'), 'Sita');
      expect(
        validateDisplayName('\u0000\u0007'),
        ProfileInputIssue.nameRequired,
      );
    });

    test('required and at most 80 characters', () {
      expect(validateDisplayName(''), ProfileInputIssue.nameRequired);
      expect(validateDisplayName('   '), ProfileInputIssue.nameRequired);
      expect(validateDisplayName('र' * 80), isNull);
      expect(validateDisplayName('र' * 81), ProfileInputIssue.nameTooLong);
    });
  });

  group('Account', () {
    const complete = UserProfile(
      id: 'u1',
      displayName: 'A',
      district: District.pune,
      preferredLanguage: AppLanguage.en,
    );

    test('onboarding steps', () {
      const fresh = Account(
        profile: UserProfile(id: 'u1'),
        roles: {},
      );
      expect(fresh.needsProfile, isTrue);
      expect(fresh.needsRole, isTrue);
      const noRole = Account(profile: complete, roles: {});
      expect(noRole.needsProfile, isFalse);
      expect(noRole.needsRole, isTrue);
      const ready = Account(profile: complete, roles: {AppRole.farmer});
      expect(ready.needsRole, isFalse);
    });

    test('equality ignores role order', () {
      expect(
        const Account(
          profile: complete,
          roles: {AppRole.farmer, AppRole.serviceProvider},
        ),
        const Account(
          profile: complete,
          roles: {AppRole.serviceProvider, AppRole.farmer},
        ),
      );
    });
  });

  group('resolveActiveRole', () {
    const both = {AppRole.farmer, AppRole.serviceProvider};

    test('no roles -> null', () {
      expect(resolveActiveRole({}, AppRole.farmer), isNull);
    });

    test('saved choice is used when the role is assigned', () {
      expect(
        resolveActiveRole(both, AppRole.serviceProvider),
        AppRole.serviceProvider,
      );
    });

    test('a saved role that is not assigned is ignored', () {
      expect(
        resolveActiveRole({AppRole.farmer}, AppRole.serviceProvider),
        AppRole.farmer,
      );
    });

    test('defaults: farmer first, otherwise the only role', () {
      expect(resolveActiveRole(both, null), AppRole.farmer);
      expect(
        resolveActiveRole({AppRole.serviceProvider}, null),
        AppRole.serviceProvider,
      );
    });
  });
}

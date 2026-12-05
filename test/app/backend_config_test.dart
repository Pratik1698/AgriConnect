import 'package:agriconnect/app/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

const _validUrl = 'https://abcdefghijklmnopqrst.supabase.co';
const _validKey = 'sb_publishable_Ab3_dE-9xYz';

BackendConfig _validate({
  String environment = 'dev',
  String url = _validUrl,
  String key = _validKey,
  bool isRelease = false,
}) => BackendConfig.validate(
  environment: environment,
  supabaseUrl: url,
  publishableKey: key,
  isRelease: isRelease,
);

Matcher _rejected(String messagePart) => throwsA(
  isA<BackendConfigException>().having(
    (e) => e.message,
    'message',
    contains(messagePart),
  ),
);

void main() {
  group('no backend configured', () {
    test('empty URL and key mean "no backend" in debug builds', () {
      final config = _validate(url: '', key: '');
      expect(config.isConfigured, isFalse);
      expect(config.supabaseUrl, isNull);
      expect(config.publishableKey, isNull);
      expect(config.environment, AppEnvironment.dev);
    });

    test('this test run has no backend configured (no dart-defines)', () {
      final config = BackendConfig.fromEnvironment();
      expect(config.isConfigured, isFalse);
      expect(config.environment, AppEnvironment.dev);
    });
  });

  group('valid configuration', () {
    test('a dev configuration is accepted', () {
      final config = _validate();
      expect(config.isConfigured, isTrue);
      expect(config.environment, AppEnvironment.dev);
      expect(config.supabaseUrl, _validUrl);
      expect(config.publishableKey, _validKey);
    });

    test('a prod configuration is accepted in a release build', () {
      final config = _validate(environment: 'prod', isRelease: true);
      expect(config.isConfigured, isTrue);
      expect(config.environment, AppEnvironment.prod);
    });
  });

  group('APP_ENV', () {
    for (final value in ['', 'production', 'DEV', 'staging']) {
      test('rejects "$value"', () {
        expect(() => _validate(environment: value), _rejected('APP_ENV'));
      });
    }
  });

  group('URL and key must be set together', () {
    test('URL without key is rejected', () {
      expect(() => _validate(key: ''), _rejected('set together'));
    });

    test('key without URL is rejected', () {
      expect(() => _validate(url: ''), _rejected('set together'));
    });
  });

  group('SUPABASE_URL', () {
    final invalid = {
      'http instead of https': 'http://abcdefghijklmnopqrst.supabase.co',
      'trailing slash': '$_validUrl/',
      'leading space': ' $_validUrl',
      'trailing space': '$_validUrl ',
      'another host': 'https://abcdefghijklmnopqrst.example.com',
      'look-alike host': 'https://abcdefghijklmnopqrst.supabase.co.evil.com',
      'ref too short': 'https://abcdefghij.supabase.co',
      'uppercase ref': 'https://ABCDEFGHIJKLMNOPQRST.supabase.co',
      'path added': '$_validUrl/rest/v1',
      'example placeholder': 'https://YOUR-PROJECT-REF.supabase.co',
    };
    invalid.forEach((name, url) {
      test('rejects $name', () {
        expect(() => _validate(url: url), _rejected('SUPABASE_URL'));
      });
    });
  });

  group('SUPABASE_PUBLISHABLE_KEY', () {
    test('rejects a secret key', () {
      expect(
        () => _validate(key: 'sb_secret_abcdef123456'),
        _rejected('secret key'),
      );
    });

    test('rejects a JWT-style (legacy anon or service_role) key', () {
      expect(
        () => _validate(key: 'eyJhbGciOiJIUzI1NiJ9.eyJyb2xlIjoiYW5vbiJ9.x'),
        _rejected('JWT'),
      );
    });

    final invalid = {
      'random text': 'not-a-key',
      'prefix only': 'sb_publishable_',
      'contains a space': 'sb_publishable_abc def',
      'example placeholder': 'sb_publishable_YOUR-KEY-HERE!',
    };
    invalid.forEach((name, key) {
      test('rejects $name', () {
        expect(() => _validate(key: key), _rejected('publishable key'));
      });
    });

    test('error messages never contain the supplied key', () {
      const secret = 'sb_secret_DO_NOT_PRINT_123';
      try {
        _validate(key: secret);
        fail('expected a BackendConfigException');
      } on BackendConfigException catch (e) {
        expect(e.toString(), isNot(contains('DO_NOT_PRINT')));
      }
    });
  });

  group('release builds', () {
    test('dev environment is rejected', () {
      expect(
        () => _validate(environment: 'dev', isRelease: true),
        _rejected('APP_ENV "prod"'),
      );
    });

    test('no backend is rejected', () {
      expect(
        () => _validate(environment: 'prod', url: '', key: '', isRelease: true),
        _rejected('backend configured'),
      );
    });
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the Android settings that protect users' data and let release
/// builds reach the backend.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  test('main manifest has the INTERNET permission', () {
    expect(
      manifest,
      contains('<uses-permission android:name="android.permission.INTERNET"/>'),
    );
  });

  test('cloud backup is disabled', () {
    expect(manifest, contains('android:allowBackup="false"'));
  });

  test('Android 12+ data extraction rules are set', () {
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
  });

  group('data_extraction_rules.xml', () {
    final rulesFile = File(
      'android/app/src/main/res/xml/data_extraction_rules.xml',
    );

    test('exists', () {
      expect(rulesFile.existsSync(), isTrue);
    });

    const domains = ['root', 'file', 'database', 'sharedpref', 'external'];

    for (final section in ['cloud-backup', 'device-transfer']) {
      test('<$section> excludes every domain and includes nothing', () {
        final rules = rulesFile.readAsStringSync();
        final match = RegExp(
          '<$section>(.*?)</$section>',
          dotAll: true,
        ).firstMatch(rules);
        expect(match, isNotNull, reason: '<$section> section missing');
        final body = match!.group(1)!;
        for (final domain in domains) {
          expect(
            body,
            contains('<exclude domain="$domain" />'),
            reason: '<$section> does not exclude "$domain"',
          );
        }
        expect(body, isNot(contains('<include')));
      });
    }
  });
}

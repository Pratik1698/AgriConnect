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

  group('auth callback deep link', () {
    final filters = RegExp(
      '<intent-filter>(.*?)</intent-filter>',
      dotAll: true,
    ).allMatches(manifest).map((m) => m.group(1)!).toList();
    final viewFilters = filters
        .where((f) => f.contains('android.intent.action.VIEW'))
        .toList();

    test('exactly one VIEW filter, for the auth callback only', () {
      expect(viewFilters, hasLength(1));
      final filter = viewFilters.single;
      expect(
        filter,
        contains('android:scheme="in.teamkrushimitra.agriconnect"'),
      );
      expect(filter, contains('android:host="auth-callback"'));
      expect(filter, contains('android.intent.category.BROWSABLE'));
      // No web links (http/https) are claimed.
      expect(filter, isNot(contains('android:scheme="http')));
      expect(filter, isNot(contains('android:autoVerify')));
    });

    test("Flutter's own deep-link navigation is disabled", () {
      expect(
        manifest,
        matches(
          RegExp(
            r'android:name="flutter_deeplinking_enabled"\s+'
            r'android:value="false"',
          ),
        ),
      );
    });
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

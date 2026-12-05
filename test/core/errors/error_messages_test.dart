import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/core/errors/error_messages.dart';
import 'package:agriconnect/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const exceptions = <AppException>[
    NoConnectionException(),
    RequestTimeoutException(),
    ServerException(),
    UnauthorizedException(),
    NotFoundException(),
    ValidationException(),
    UnknownAppException(),
  ];

  for (final locale in const [Locale('en'), Locale('mr')]) {
    group('${locale.languageCode}:', () {
      final l10n = lookupAppLocalizations(locale);

      test('every exception type has a non-empty message', () {
        for (final exception in exceptions) {
          expect(
            errorMessage(l10n, exception).trim(),
            isNotEmpty,
            reason: '${exception.runtimeType}',
          );
        }
      });

      test('every exception type has a distinct message', () {
        final messages = exceptions.map((e) => errorMessage(l10n, e)).toSet();
        expect(messages.length, exceptions.length);
      });

      test('errors that are not AppException get the generic message', () {
        expect(errorMessage(l10n, StateError('internal')), l10n.errorUnknown);
        expect(errorMessage(l10n, 'some string'), l10n.errorUnknown);
      });

      test('technical details never appear in the message', () {
        const secretDetail = 'SocketException: host lookup failed';
        expect(
          errorMessage(l10n, const NoConnectionException(secretDetail)),
          isNot(contains(secretDetail)),
        );
      });
    });
  }

  test('English and Marathi messages differ (translations exist)', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final mr = lookupAppLocalizations(const Locale('mr'));
    for (final exception in exceptions) {
      expect(errorMessage(mr, exception), isNot(errorMessage(en, exception)));
    }
  });
}

import 'dart:async';
import 'dart:io';

import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/features/auth/data/auth_error_mapper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

AuthFailureReason? _reason(AppException e) =>
    e is AuthFailureException ? e.reason : null;

void main() {
  group('mapAuthError', () {
    test('no network -> NoConnectionException', () {
      expect(
        mapAuthError(
          AuthRetryableFetchException(message: 'Failed host lookup'),
        ),
        isA<NoConnectionException>(),
      );
      expect(
        mapAuthError(const SocketException('x')),
        isA<NoConnectionException>(),
      );
      expect(
        mapAuthError(http.ClientException('x')),
        isA<NoConnectionException>(),
      );
    });

    test('timeout -> RequestTimeoutException', () {
      expect(
        mapAuthError(TimeoutException('slow')),
        isA<RequestTimeoutException>(),
      );
    });

    test('5xx -> ServerException', () {
      expect(
        mapAuthError(AuthRetryableFetchException(statusCode: '503')),
        isA<ServerException>(),
      );
      expect(
        mapAuthError(const AuthApiException('x', statusCode: '500')),
        isA<ServerException>(),
      );
    });

    final codes = <String, AuthFailureReason>{
      'invalid_credentials': AuthFailureReason.invalidCredentials,
      'email_not_confirmed': AuthFailureReason.emailNotConfirmed,
      'user_already_exists': AuthFailureReason.emailAlreadyRegistered,
      'email_exists': AuthFailureReason.emailAlreadyRegistered,
      'weak_password': AuthFailureReason.weakPassword,
      'over_email_send_rate_limit': AuthFailureReason.rateLimited,
      'over_request_rate_limit': AuthFailureReason.rateLimited,
      'same_password': AuthFailureReason.samePassword,
      'otp_expired': AuthFailureReason.linkInvalid,
      'flow_state_expired': AuthFailureReason.linkInvalid,
      'flow_state_not_found': AuthFailureReason.linkInvalid,
      'bad_code_verifier': AuthFailureReason.linkInvalid,
      'signup_disabled': AuthFailureReason.signupDisabled,
      'email_provider_disabled': AuthFailureReason.signupDisabled,
    };
    for (final MapEntry(key: code, value: reason) in codes.entries) {
      test('code $code -> $reason', () {
        expect(
          _reason(
            mapAuthError(AuthApiException('m', statusCode: '400', code: code)),
          ),
          reason,
        );
      });
    }

    test('weak password exception -> weakPassword', () {
      final error = AuthWeakPasswordException(
        message: 'weak',
        statusCode: '422',
        reasons: const ['length'],
      );
      expect(_reason(mapAuthError(error)), AuthFailureReason.weakPassword);
    });

    test('429 without a known code -> rateLimited', () {
      expect(
        _reason(mapAuthError(const AuthApiException('m', statusCode: '429'))),
        AuthFailureReason.rateLimited,
      );
      expect(
        _reason(mapAuthError(AuthRetryableFetchException(statusCode: '429'))),
        AuthFailureReason.rateLimited,
      );
    });

    test('expired session -> UnauthorizedException', () {
      expect(
        mapAuthError(AuthSessionMissingException()),
        isA<UnauthorizedException>(),
      );
      expect(
        mapAuthError(
          const AuthApiException(
            'm',
            statusCode: '403',
            code: 'session_not_found',
          ),
        ),
        isA<UnauthorizedException>(),
      );
    });

    test('validation codes -> ValidationException', () {
      expect(
        mapAuthError(
          const AuthApiException(
            'm',
            statusCode: '400',
            code: 'email_address_invalid',
          ),
        ),
        isA<ValidationException>(),
      );
    });

    test('anything else -> UnknownAppException', () {
      expect(mapAuthError(StateError('x')), isA<UnknownAppException>());
      expect(
        mapAuthError(const AuthApiException('m', statusCode: '418')),
        isA<UnknownAppException>(),
      );
    });

    test(
      'debug message never contains the server message (may hold email)',
      () {
        final mapped = mapAuthError(
          const AuthApiException(
            'User farmer@example.com not found',
            statusCode: '400',
            code: 'invalid_credentials',
          ),
        );
        expect(mapped.toString(), isNot(contains('farmer@example.com')));
      },
    );
  });

  group('mapAuthLinkError', () {
    test('bad or expired link -> linkInvalid', () {
      for (final error in [
        AuthException(
          'Email link is invalid or has expired',
          code: 'access_denied',
        ),
        AuthException('Code verifier could not be found in local storage.'),
        const AuthApiException(
          'm',
          statusCode: '404',
          code: 'flow_state_not_found',
        ),
      ]) {
        expect(
          _reason(mapAuthLinkError(error)!),
          AuthFailureReason.linkInvalid,
        );
      }
    });

    test('background refresh failures are ignored', () {
      expect(mapAuthLinkError(AuthRetryableFetchException()), isNull);
      expect(mapAuthLinkError(StateError('x')), isNull);
    });
  });
}

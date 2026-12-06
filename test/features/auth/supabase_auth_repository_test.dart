import 'dart:async';
import 'dart:convert';

import 'package:agriconnect/app/app_config.dart';
import 'package:agriconnect/core/backend/auth_callback.dart';
import 'package:agriconnect/core/backend/pkce_verifier_storage.dart';
import 'package:agriconnect/core/backend/supabase_providers.dart';
import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/features/auth/application/auth_providers.dart';
import 'package:agriconnect/features/auth/data/supabase_auth_repository.dart';
import 'package:agriconnect/features/auth/domain/auth_repository.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/mock_supabase.dart';

const _userId = '11111111-1111-4111-8111-111111111111';
const _email = 'farmer@example.com';

void main() {
  late List<http.Request> requests;
  late SupabaseClient client;
  late SupabaseAuthRepository repository;

  /// Answers requests with [respond]; records every request.
  void useServer(FutureOr<http.Response> Function(http.Request) respond) {
    requests = [];
    client = mockSupabaseClient((request) async {
      requests.add(request);
      return respond(request);
    });
    repository = SupabaseAuthRepository(
      client.auth,
      requestTimeout: const Duration(milliseconds: 200),
    );
    addTearDown(client.dispose);
  }

  Map<String, dynamic> bodyOf(http.Request request) =>
      jsonDecode(request.body) as Map<String, dynamic>;

  group('signIn', () {
    test('signs in with a normalised email and reports SignedIn', () async {
      useServer((_) => jsonResponse(testSessionJson(_userId, _email)));
      final statuses = <AuthStatus>[];
      final sub = repository.statusChanges().listen(statuses.add);
      addTearDown(sub.cancel);

      await repository.signIn(email: '  Farmer@Example.com ', password: 'pw');

      final request = requests.single;
      expect(request.url.path, '/auth/v1/token');
      expect(request.url.queryParameters['grant_type'], 'password');
      expect(bodyOf(request)['email'], _email);
      expect(
        repository.currentStatus,
        const SignedIn(userId: _userId, email: _email),
      );
      await Future<void>.delayed(Duration.zero);
      expect(statuses.last, const SignedIn(userId: _userId, email: _email));
    });

    test('wrong password -> invalidCredentials', () async {
      useServer(
        (_) => jsonResponse({
          'code': 'invalid_credentials',
          'msg': 'Invalid login credentials',
        }, 400),
      );
      await expectLater(
        repository.signIn(email: _email, password: 'wrong'),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.invalidCredentials,
          ),
        ),
      );
      expect(repository.currentStatus, const SignedOut());
    });

    test('unconfirmed email -> emailNotConfirmed', () async {
      useServer(
        (_) => jsonResponse({'code': 'email_not_confirmed', 'msg': 'x'}, 400),
      );
      await expectLater(
        repository.signIn(email: _email, password: 'pw'),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.emailNotConfirmed,
          ),
        ),
      );
    });

    test('no network -> NoConnectionException', () async {
      useServer((_) => throw http.ClientException('Failed host lookup'));
      await expectLater(
        repository.signIn(email: _email, password: 'pw'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('rate limited -> rateLimited', () async {
      useServer(
        (_) =>
            jsonResponse({'code': 'over_request_rate_limit', 'msg': 'x'}, 429),
      );
      await expectLater(
        repository.signIn(email: _email, password: 'pw'),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.rateLimited,
          ),
        ),
      );
    });

    test('slow server -> RequestTimeoutException', () async {
      useServer((_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
        return jsonResponse(testSessionJson(_userId, _email));
      });
      await expectLater(
        repository.signIn(email: _email, password: 'pw'),
        throwsA(isA<RequestTimeoutException>()),
      );
    });
  });

  group('signUp', () {
    test('sends the app callback link and uses PKCE', () async {
      useServer((_) => jsonResponse(testUserJson(_userId, _email)));
      final result = await repository.signUp(
        email: 'Farmer@Example.com',
        password: 'shetkari1',
      );
      expect(result, SignUpResult.confirmationRequired);
      final request = requests.single;
      expect(request.url.path, '/auth/v1/signup');
      expect(request.url.queryParameters['redirect_to'], AuthCallback.url);
      expect(bodyOf(request)['email'], _email);
      expect(bodyOf(request)['code_challenge'], isNotEmpty);
      expect(repository.currentStatus, const SignedOut());
    });

    test('confirmation disabled on the server -> signed in at once', () async {
      useServer((_) => jsonResponse(testSessionJson(_userId, _email)));
      final result = await repository.signUp(email: _email, password: 'x1');
      expect(result, SignUpResult.signedIn);
      expect(repository.currentStatus, isA<SignedIn>());
    });

    test('existing email is not revealed (same result as new)', () async {
      // Supabase answers an existing, confirmed email with a user object and
      // no session, exactly like a new registration.
      useServer(
        (_) => jsonResponse({
          ...testUserJson(_userId, _email),
          'identities': <Object>[],
        }),
      );
      expect(
        await repository.signUp(email: _email, password: 'shetkari1'),
        SignUpResult.confirmationRequired,
      );
    });

    test('weak password from the server -> weakPassword', () async {
      useServer(
        (_) => jsonResponse({
          'code': 'weak_password',
          'msg': 'weak',
          'weak_password': {
            'reasons': ['length'],
          },
        }, 422),
      );
      await expectLater(
        repository.signUp(email: _email, password: 'x'),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.weakPassword,
          ),
        ),
      );
    });
  });

  group('password reset', () {
    test('sends the reset email with the app callback link', () async {
      useServer((_) => jsonResponse(<String, Object?>{}));
      await repository.sendPasswordReset(' Farmer@Example.com');
      final request = requests.single;
      expect(request.url.path, '/auth/v1/recover');
      expect(request.url.queryParameters['redirect_to'], AuthCallback.url);
      expect(bodyOf(request)['email'], _email);
    });

    test('opening the reset link starts password recovery', () async {
      useServer((request) {
        if (request.url.path == '/auth/v1/recover') {
          return jsonResponse(<String, Object?>{});
        }
        if (request.url.path == '/auth/v1/token') {
          return jsonResponse(testSessionJson(_userId, _email));
        }
        return http.Response('', 404);
      });
      final statuses = <AuthStatus>[];
      final sub = repository.statusChanges().listen(statuses.add);
      addTearDown(sub.cancel);

      await repository.sendPasswordReset(_email);
      // What supabase_flutter does when the deep link arrives.
      await client.auth.getSessionFromUrl(
        Uri.parse('${AuthCallback.url}?code=test-auth-code'),
      );
      await Future<void>.delayed(Duration.zero);

      final exchange = requests.last;
      expect(exchange.url.queryParameters['grant_type'], 'pkce');
      expect(bodyOf(exchange)['code_verifier'], isNotEmpty);
      expect(
        statuses.last,
        const RecoveringPassword(userId: _userId, email: _email),
      );
    });

    test('updatePassword without a session -> UnauthorizedException', () async {
      useServer((_) => jsonResponse(<String, Object?>{}));
      await expectLater(
        repository.updatePassword('shetkari1'),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(requests, isEmpty);
    });

    test('updatePassword sends the new password', () async {
      useServer((request) {
        if (request.url.path == '/auth/v1/token') {
          return jsonResponse(testSessionJson(_userId, _email));
        }
        return jsonResponse(testUserJson(_userId, _email));
      });
      await repository.signIn(email: _email, password: 'old');
      await repository.updatePassword('shetkari2');
      final request = requests.last;
      expect(request.method, 'PUT');
      expect(request.url.path, '/auth/v1/user');
      expect(bodyOf(request)['password'], 'shetkari2');
    });

    test('same password -> samePassword', () async {
      useServer((request) {
        if (request.url.path == '/auth/v1/token') {
          return jsonResponse(testSessionJson(_userId, _email));
        }
        return jsonResponse({'code': 'same_password', 'msg': 'x'}, 422);
      });
      await repository.signIn(email: _email, password: 'old');
      await expectLater(
        repository.updatePassword('old'),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.samePassword,
          ),
        ),
      );
    });
  });

  group('signOut', () {
    test('signs out locally even when the server is unreachable', () async {
      useServer((request) {
        if (request.url.path == '/auth/v1/token') {
          return jsonResponse(testSessionJson(_userId, _email));
        }
        throw http.ClientException('offline');
      });
      await repository.signIn(email: _email, password: 'pw');
      await repository.signOut();
      expect(repository.currentStatus, const SignedOut());
      expect(requests.last.url.path, '/auth/v1/logout');
    });
  });

  group('signOutEverywhere', () {
    test('asks the server to revoke all sessions and signs out here', () async {
      useServer((request) {
        if (request.url.path == '/auth/v1/token') {
          return jsonResponse(testSessionJson(_userId, _email));
        }
        return http.Response('', 204);
      });
      await repository.signIn(email: _email, password: 'pw');
      await repository.signOutEverywhere();
      final request = requests.last;
      expect(request.method, 'POST');
      expect(request.url.path, '/auth/v1/logout');
      expect(request.url.queryParameters['scope'], 'global');
      expect(request.headers['Authorization'], startsWith('Bearer '));
      expect(repository.currentStatus, const SignedOut());
    });

    test('server unreachable: signed out here, but the failure is reported '
        '(other sessions were not revoked by this call)', () async {
      useServer((request) {
        if (request.url.path == '/auth/v1/token') {
          return jsonResponse(testSessionJson(_userId, _email));
        }
        throw http.ClientException('offline');
      });
      await repository.signIn(email: _email, password: 'pw');
      await expectLater(
        repository.signOutEverywhere(),
        throwsA(isA<NoConnectionException>()),
      );
      expect(repository.currentStatus, const SignedOut());
    });
  });

  // Regression (M1): Supabase stores a new link verifier before each email
  // request, even when the request is then refused. A refused request must
  // not break the link in the email that was sent before.
  group('email-link verifier after a refused request', () {
    const verifierKey = 'supabase.auth.token-code-verifier';
    late PkceVerifierStorage pkce;

    /// Like [useServer], with the encrypted verifier storage shared by the
    /// Supabase client and the repository (as in the app).
    void useServerWithPkce(
      FutureOr<http.Response> Function(http.Request) respond,
    ) {
      FlutterSecureStorage.setMockInitialValues({});
      pkce = PkceVerifierStorage(environment: AppEnvironment.dev);
      requests = [];
      client = mockSupabaseClient((request) async {
        requests.add(request);
        return respond(request);
      }, pkceStorage: pkce);
      repository = SupabaseAuthRepository(
        client.auth,
        requestTimeout: const Duration(milliseconds: 200),
        pkceStorage: pkce,
      );
      addTearDown(client.dispose);
    }

    Future<String?> verifier() => pkce.getItem(key: verifierKey);

    /// Answers the first request with 200 and later ones with [later].
    FutureOr<http.Response> Function(http.Request) firstOkThen(
      FutureOr<http.Response> Function() later,
    ) {
      var count = 0;
      return (_) => count++ == 0 ? jsonResponse(<String, Object?>{}) : later();
    }

    http.Response tooMany() =>
        jsonResponse({'code': 'over_email_send_rate_limit', 'msg': 'x'}, 429);

    test('429 on a second reset: the first email link still works', () async {
      var exchangedWith = '';
      var resetCount = 0;
      useServerWithPkce((request) {
        if (request.url.path == '/auth/v1/recover') {
          return resetCount++ == 0
              ? jsonResponse(<String, Object?>{})
              : tooMany();
        }
        // The link from the first email is opened: code exchange.
        exchangedWith = bodyOf(request)['code_verifier'] as String;
        return jsonResponse(testSessionJson(_userId, _email));
      });

      await repository.sendPasswordReset(_email);
      final first = await verifier();
      expect(first, endsWith('/passwordRecovery'));

      await expectLater(
        repository.sendPasswordReset(_email),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.rateLimited,
          ),
        ),
      );
      expect(await verifier(), first);

      await client.auth.exchangeCodeForSession('code-from-first-email');
      expect(exchangedWith, first!.split('/').first);
      expect(await verifier(), isNull); // used up
    });

    test('400 on a resend keeps the earlier verifier', () async {
      useServerWithPkce(
        firstOkThen(
          () => jsonResponse({'code': 'validation_failed', 'msg': 'x'}, 400),
        ),
      );
      await repository.resendConfirmation(_email);
      final first = await verifier();
      await expectLater(
        repository.resendConfirmation(_email),
        throwsA(isA<ValidationException>()),
      );
      expect(await verifier(), first);
    });

    test('a refused sign-up keeps the earlier verifier', () async {
      useServerWithPkce(
        firstOkThen(
          () => jsonResponse({
            'code': 'weak_password',
            'msg': 'x',
            'weak_password': {'reasons': <String>[]},
          }, 422),
        ),
      );
      await repository.sendPasswordReset(_email);
      final first = await verifier();
      await expectLater(
        repository.signUp(email: _email, password: 'shetkari1'),
        throwsA(isA<AuthFailureException>()),
      );
      expect(await verifier(), first);
    });

    test('refused with no earlier verifier: none is left behind', () async {
      useServerWithPkce((_) => tooMany());
      await expectLater(
        repository.sendPasswordReset(_email),
        throwsA(isA<AuthFailureException>()),
      );
      expect(await verifier(), isNull);
    });

    test(
      'network failure: the new verifier is kept (email may be sent)',
      () async {
        useServerWithPkce(
          firstOkThen(() => throw http.ClientException('offline')),
        );
        await repository.sendPasswordReset(_email);
        final first = await verifier();
        await expectLater(
          repository.sendPasswordReset(_email),
          throwsA(isA<NoConnectionException>()),
        );
        final now = await verifier();
        expect(now, isNotNull);
        expect(now, isNot(first));
      },
    );

    test('timeout: the new verifier is kept (email may be sent)', () async {
      useServerWithPkce(
        firstOkThen(() async {
          await Future<void>.delayed(const Duration(milliseconds: 600));
          return jsonResponse(<String, Object?>{});
        }),
      );
      await repository.sendPasswordReset(_email);
      final first = await verifier();
      await expectLater(
        repository.sendPasswordReset(_email),
        throwsA(isA<RequestTimeoutException>()),
      );
      final now = await verifier();
      expect(now, isNotNull);
      expect(now, isNot(first));
      // Let the slow answer finish before the client is closed.
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });

    test('the app gives the repository the same storage as Supabase', () async {
      useServerWithPkce(firstOkThen(tooMany));
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          pkceVerifierStorageProvider.overrideWithValue(pkce),
        ],
      );
      addTearDown(container.dispose);
      final appRepository = container.read(authRepositoryProvider)!;

      await appRepository.sendPasswordReset(_email);
      final first = await verifier();
      await expectLater(
        appRepository.sendPasswordReset(_email),
        throwsA(isA<AuthFailureException>()),
      );
      expect(await verifier(), first);
    });

    test('server error (5xx): the new verifier is kept', () async {
      useServerWithPkce(
        firstOkThen(() => jsonResponse({'code': 'unexpected_failure'}, 500)),
      );
      await repository.sendPasswordReset(_email);
      final first = await verifier();
      await expectLater(
        repository.sendPasswordReset(_email),
        throwsA(isA<ServerException>()),
      );
      expect(await verifier(), isNot(first));
    });
  });

  test('resendConfirmation resends the sign-up email', () async {
    useServer((_) => jsonResponse(<String, Object?>{}));
    await repository.resendConfirmation('Farmer@Example.com');
    final request = requests.single;
    expect(request.url.path, '/auth/v1/resend');
    expect(bodyOf(request)['type'], 'signup');
    expect(bodyOf(request)['email'], _email);
  });
}

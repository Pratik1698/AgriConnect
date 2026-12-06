import 'package:agriconnect/app/app_routes.dart';
import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/core/formatting/formatters.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_repositories.dart';
import '../helpers/pump_localized.dart';

const _signedIn = SignedIn(
  userId: 'user-1',
  email: 'a.very.long.email.address.for.testing@example.com',
);

FakeAccountRepository _account(Set<AppRole> roles) => FakeAccountRepository(
  displayName: 'रमेश बाळासाहेब पाटील-देशमुख',
  district: District.kolhapur,
  preferredLanguage: AppLanguage.mr,
  roles: roles,
);

/// Each case starts the app in a state and optionally navigates further.
final _cases =
    <
      String,
      ({
        AuthStatus auth,
        FakeAccountRepository Function() accounts,
        Future<void> Function(WidgetTester tester)? then,
      })
    >{
      'login with errors': (
        auth: const SignedOut(),
        accounts: FakeAccountRepository.new,
        then: (tester) async {
          await openLogin(tester);
          await tapVisible(tester, find.byType(FilledButton).first);
        },
      ),
      'register with errors': (
        auth: const SignedOut(),
        accounts: FakeAccountRepository.new,
        then: (tester) async {
          _router(tester).push(AppRoutes.register);
          await tester.pumpAndSettle();
          await tapVisible(tester, find.byType(FilledButton).first);
        },
      ),
      'check email': (
        auth: const SignedOut(),
        accounts: FakeAccountRepository.new,
        then: (tester) async {
          _router(tester).go(AppRoutes.checkEmail, extra: _signedIn.email);
          await tester.pumpAndSettle();
        },
      ),
      'forgot password': (
        auth: const SignedOut(),
        accounts: FakeAccountRepository.new,
        then: (tester) async {
          _router(tester).push(AppRoutes.forgotPassword);
          await tester.pumpAndSettle();
          await tapVisible(tester, find.byType(FilledButton).first);
        },
      ),
      'reset password with errors': (
        auth: const RecoveringPassword(userId: 'user-1'),
        accounts: () => _account({AppRole.farmer}),
        then: (tester) => tapVisible(tester, find.byType(FilledButton).first),
      ),
      'complete profile with errors': (
        auth: _signedIn,
        accounts: FakeAccountRepository.new,
        then: (tester) => tapVisible(tester, find.byType(FilledButton).first),
      ),
      'choose role with error': (
        auth: _signedIn,
        accounts: () => _account({}),
        then: (tester) => tapVisible(tester, find.byType(FilledButton).first),
      ),
      'home with both roles': (
        auth: _signedIn,
        accounts: () => _account({AppRole.farmer, AppRole.serviceProvider}),
        then: null,
      ),
      'account with one role': (
        auth: _signedIn,
        accounts: () => _account({AppRole.farmer}),
        then: (tester) async {
          _router(tester).push(AppRoutes.account);
          await tester.pumpAndSettle();
        },
      ),
      'account with both roles': (
        auth: _signedIn,
        accounts: () => _account({AppRole.farmer, AppRole.serviceProvider}),
        then: (tester) async {
          _router(tester).push(AppRoutes.account);
          await tester.pumpAndSettle();
        },
      ),
      'splash with error': (
        auth: _signedIn,
        accounts: () =>
            _account({AppRole.farmer})..nextError = const ServerException(),
        then: null,
      ),
    };

GoRouter _router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first));

void main() {
  setUpAll(configureWesternDigits);

  for (final locale in const [Locale('en', 'IN'), Locale('mr', 'IN')]) {
    group('small phone, 200% text, ${locale.languageCode}:', () {
      for (final MapEntry(key: name, value: setup) in _cases.entries) {
        testWidgets(name, (tester) async {
          useSmallPhoneScreen(tester);
          await startTestApp(
            tester,
            auth: FakeAuthRepository(initial: setup.auth),
            accounts: setup.accounts(),
            phoneLocale: locale,
            textScale: 2.0,
            savedPreferences: {'agriconnect.locale': locale.languageCode},
          );
          await setup.then?.call(tester);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }
}

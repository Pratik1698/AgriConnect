import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/core/formatting/formatters.dart';
import 'package:agriconnect/features/account/data/active_role_store.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/account/presentation/account_screen.dart';
import 'package:agriconnect/features/account/presentation/choose_role_screen.dart';
import 'package:agriconnect/features/account/presentation/home_screen.dart';
import 'package:agriconnect/features/account/presentation/profile_form_screen.dart';
import 'package:agriconnect/features/account/presentation/splash_screen.dart';
import 'package:agriconnect/features/auth/data/pending_recovery_store.dart';
import 'package:agriconnect/features/auth/domain/auth_repository.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:agriconnect/features/auth/presentation/check_email_screen.dart';
import 'package:agriconnect/features/auth/presentation/forgot_password_screen.dart';
import 'package:agriconnect/features/auth/presentation/login_screen.dart';
import 'package:agriconnect/features/auth/presentation/register_screen.dart';
import 'package:agriconnect/features/auth/presentation/reset_password_screen.dart';
import 'package:agriconnect/features/discovery/presentation/farmer_home_screen.dart';
import 'package:agriconnect/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_repositories.dart';

const _signedIn = SignedIn(userId: 'user-1', email: 'farmer@example.com');

FakeAccountRepository _readyAccount({Set<AppRole>? roles}) =>
    FakeAccountRepository(
      displayName: 'Ramesh',
      district: District.sangli,
      preferredLanguage: AppLanguage.en,
      roles: roles ?? {AppRole.farmer},
    );

Finder _field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  setUpAll(configureWesternDigits);

  final en = lookupAppLocalizations(const Locale('en'));
  final mr = lookupAppLocalizations(const Locale('mr'));

  group('new user, English', () {
    testWidgets('login -> profile -> roles -> home -> switch -> sign out', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      final accounts = FakeAccountRepository();
      await startTestApp(tester, auth: auth, accounts: accounts);
      // D1: the app opens on the farmer home; login is optional.
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
      await openLogin(tester);
      expect(find.byType(LoginScreen), findsOneWidget);

      // Empty form: validation messages, no request.
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.loginButton),
      );
      expect(find.text(en.validationEmailRequired), findsOneWidget);
      expect(find.text(en.validationPasswordRequired), findsOneWidget);
      expect(auth.calls, isEmpty);

      // Invalid email.
      await tester.enterText(_field(en.authEmailLabel), 'not-an-email');
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.loginButton),
      );
      expect(find.text(en.validationEmailInvalid), findsOneWidget);

      // Wrong password: plain-language error, still on login.
      await tester.enterText(_field(en.authEmailLabel), 'Farmer@Example.com');
      await tester.enterText(_field(en.authPasswordLabel), 'wrong');
      auth.nextError = const AuthFailureException(
        AuthFailureReason.invalidCredentials,
      );
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.loginButton),
      );
      expect(find.text(en.authErrorInvalidCredentials), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);

      // Correct password: new account goes to the profile form.
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.loginButton),
      );
      expect(auth.calls.last, 'signIn:farmer@example.com');
      expect(find.byType(ProfileFormScreen), findsOneWidget);
      expect(accounts.calls, ['loadAccount:user-1']);

      // Profile: name and district are required.
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.profileSaveButton),
      );
      expect(find.text(en.validationNameRequired), findsOneWidget);
      expect(find.text(en.validationDistrictRequired), findsOneWidget);

      await tester.enterText(_field(en.profileNameLabel), '  Ramesh  Patil ');
      await tapVisible(tester, find.byType(DropdownButtonFormField<District>));
      await tester.tap(find.text(en.districtKolhapur).last);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(en.languageEnglish).last);
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.profileSaveButton),
      );
      expect(accounts.displayName, 'Ramesh Patil');
      expect(accounts.district, District.kolhapur);
      expect(accounts.preferredLanguage, AppLanguage.en);

      // Roles: at least one is required.
      expect(find.byType(ChooseRoleScreen), findsOneWidget);
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.chooseRoleButton),
      );
      expect(find.text(en.validationRoleRequired), findsOneWidget);
      await tapVisible(tester, find.text(en.roleFarmer));
      await tapVisible(tester, find.text(en.roleServiceProvider));
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.chooseRoleButton),
      );
      expect(accounts.roles, {AppRole.farmer, AppRole.serviceProvider});

      // Home opens in farmer mode, can switch to provider mode.
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text(en.homeFarmerMode), findsOneWidget);
      expect(find.text(en.homeWelcome('Ramesh Patil')), findsOneWidget);
      await tapVisible(
        tester,
        find.text(en.switchModeButton(en.homeProviderMode)),
      );
      expect(find.text(en.homeProviderMode), findsWidgets);
      expect(find.text(en.homeProviderComingSoon), findsOneWidget);

      // Account screen -> sign out -> farmer home (D1).
      await tapVisible(tester, find.byTooltip(en.accountTitle));
      expect(find.byType(AccountScreen), findsOneWidget);
      await tapVisible(tester, find.text(en.signOutButton));
      expect(auth.calls.last, 'signOut');
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
    });

    testWidgets('register -> check email -> resend -> back to login', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      await openLogin(tester);
      await tapVisible(tester, find.text(en.loginCreateAccount));
      expect(find.byType(RegisterScreen), findsOneWidget);

      await tester.enterText(_field(en.authEmailLabel), 'new@example.com');
      await tester.enterText(_field(en.authPasswordLabel), 'short');
      await tester.enterText(_field(en.authConfirmPasswordLabel), 'other');
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.registerButton),
      );
      expect(find.text(en.validationPasswordWeak), findsOneWidget);
      expect(find.text(en.validationPasswordMismatch), findsOneWidget);
      expect(auth.calls, isEmpty);

      await tester.enterText(_field(en.authPasswordLabel), 'shetkari1');
      await tester.enterText(_field(en.authConfirmPasswordLabel), 'shetkari1');
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.registerButton),
      );
      expect(auth.calls, ['signUp:new@example.com']);
      expect(find.byType(CheckEmailScreen), findsOneWidget);
      expect(find.text(en.checkEmailBody('new@example.com')), findsOneWidget);

      await tapVisible(tester, find.text(en.checkEmailResend));
      expect(auth.calls.last, 'resendConfirmation:new@example.com');
      expect(find.text(en.checkEmailResent), findsOneWidget);
      // L2: no second resend from this screen (each email replaces the
      // previous link, and Supabase allows only a few emails).
      expect(find.text(en.checkEmailResend), findsNothing);

      await tapVisible(tester, find.text(en.backToLogin));
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('a failed resend keeps the resend button', (tester) async {
      final auth = FakeAuthRepository();
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      await openLogin(tester);
      await tapVisible(tester, find.text(en.loginCreateAccount));
      await tester.enterText(_field(en.authEmailLabel), 'new@example.com');
      await tester.enterText(_field(en.authPasswordLabel), 'shetkari1');
      await tester.enterText(_field(en.authConfirmPasswordLabel), 'shetkari1');
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.registerButton),
      );
      auth.nextError = const AuthFailureException(
        AuthFailureReason.rateLimited,
      );
      await tapVisible(tester, find.text(en.checkEmailResend));
      expect(find.text(en.authErrorRateLimited), findsOneWidget);
      expect(find.text(en.checkEmailResent), findsNothing);
      expect(find.text(en.checkEmailResend), findsOneWidget);
    });

    // L1: messages shown by a submit follow a later language switch.
    testWidgets('login validation messages follow a language switch', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      await openLogin(tester);
      await tester.enterText(_field(en.authEmailLabel), 'not-an-email');
      // No message before the first submit.
      expect(find.text(en.validationEmailInvalid), findsNothing);
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.loginButton),
      );
      expect(find.text(en.validationEmailInvalid), findsOneWidget);
      expect(find.text(en.validationPasswordRequired), findsOneWidget);

      await tapVisible(tester, find.byTooltip(en.languageSwitchTooltip));
      await tapVisible(
        tester,
        find.widgetWithText(CheckedPopupMenuItem<String>, mr.languageMarathi),
      );
      expect(find.text(mr.validationEmailInvalid), findsOneWidget);
      expect(find.text(mr.validationPasswordRequired), findsOneWidget);
      expect(find.text(en.validationEmailInvalid), findsNothing);
      expect(find.text(en.validationPasswordRequired), findsNothing);
      expect(auth.calls, isEmpty);
    });

    testWidgets('registration messages follow a language switch', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      await openLogin(tester);
      await tapVisible(tester, find.text(en.loginCreateAccount));
      await tester.enterText(_field(en.authEmailLabel), 'new@example.com');
      await tester.enterText(_field(en.authPasswordLabel), 'short');
      await tester.enterText(_field(en.authConfirmPasswordLabel), 'other');
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.registerButton),
      );
      expect(find.text(en.validationPasswordWeak), findsOneWidget);

      await tapVisible(tester, find.byTooltip(en.languageSwitchTooltip));
      await tapVisible(
        tester,
        find.widgetWithText(CheckedPopupMenuItem<String>, mr.languageMarathi),
      );
      expect(find.text(mr.validationPasswordWeak), findsOneWidget);
      expect(find.text(mr.validationPasswordMismatch), findsOneWidget);
      expect(find.text(en.validationPasswordWeak), findsNothing);

      expect(auth.calls, isEmpty);
    });

    testWidgets('registration when confirmation is off signs in directly', (
      tester,
    ) async {
      final auth = FakeAuthRepository()..signUpResult = SignUpResult.signedIn;
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      await openLogin(tester);
      await tapVisible(tester, find.text(en.loginCreateAccount));
      await tester.enterText(_field(en.authEmailLabel), 'new@example.com');
      await tester.enterText(_field(en.authPasswordLabel), 'shetkari1');
      await tester.enterText(_field(en.authConfirmPasswordLabel), 'shetkari1');
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.registerButton),
      );
      expect(find.byType(ProfileFormScreen), findsOneWidget);
    });

    testWidgets('unconfirmed email on login offers to resend', (tester) async {
      final auth = FakeAuthRepository();
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      await openLogin(tester);
      await tester.enterText(_field(en.authEmailLabel), 'new@example.com');
      await tester.enterText(_field(en.authPasswordLabel), 'shetkari1');
      auth.nextError = const AuthFailureException(
        AuthFailureReason.emailNotConfirmed,
      );
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.loginButton),
      );
      expect(find.text(en.authErrorEmailNotConfirmed), findsOneWidget);
      await tapVisible(tester, find.text(en.checkEmailResend));
      expect(auth.calls.last, 'resendConfirmation:new@example.com');
      expect(find.text(en.checkEmailResent), findsOneWidget);
    });

    testWidgets('no internet on login shows the offline message', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      await openLogin(tester);
      await tester.enterText(_field(en.authEmailLabel), 'farmer@example.com');
      await tester.enterText(_field(en.authPasswordLabel), 'shetkari1');
      auth.nextError = const NoConnectionException();
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.loginButton),
      );
      expect(find.text(en.errorNoConnection), findsOneWidget);
    });
  });

  group('password reset', () {
    testWidgets('request a reset link', (tester) async {
      final auth = FakeAuthRepository();
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      await openLogin(tester);
      await tester.enterText(_field(en.authEmailLabel), 'Farmer@example.com');
      await tapVisible(tester, find.text(en.loginForgotPassword));
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      // The typed email is carried over.
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.forgotButton),
      );
      expect(auth.calls, ['sendPasswordReset:farmer@example.com']);
      expect(find.text(en.forgotSent('farmer@example.com')), findsOneWidget);
    });

    testWidgets('opening the link forces a new password, then login', (
      tester,
    ) async {
      final auth = FakeAuthRepository(initial: _signedIn);
      await startTestApp(tester, auth: auth, accounts: _readyAccount());
      expect(find.byType(HomeScreen), findsOneWidget);

      auth.emit(const RecoveringPassword(userId: 'user-1'));
      await tester.pumpAndSettle();
      expect(find.byType(ResetPasswordScreen), findsOneWidget);

      // A token refresh does not let the user skip the reset.
      auth.emit(_signedIn);
      await tester.pumpAndSettle();
      expect(find.byType(ResetPasswordScreen), findsOneWidget);

      await tester.enterText(_field(en.resetNewPasswordLabel), 'shetkari2');
      await tester.enterText(_field(en.authConfirmPasswordLabel), 'shetkari2');
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.resetButton),
      );
      // F7: every session ends; the user logs in again with the new password.
      expect(auth.calls.sublist(auth.calls.length - 2), [
        'updatePassword',
        'signOutEverywhere',
      ]);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(find.text(en.resetSuccess), findsOneWidget);
    });

    testWidgets('closing the app during a reset does not skip it', (
      tester,
    ) async {
      // Restart with the recovery session restored by Supabase and the
      // pending-reset marker saved before the app was closed.
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: _readyAccount(),
        savedPreferences: {PendingRecoveryStore.storageKey: 'user-1'},
      );
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('an expired email link shows a message', (tester) async {
      final auth = FakeAuthRepository();
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      auth.emitError(const AuthFailureException(AuthFailureReason.linkInvalid));
      await tester.pumpAndSettle();
      expect(find.text(en.authErrorLinkInvalid), findsOneWidget);
      // D1: signed-out users stay on the farmer home.
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
    });
  });

  group('returning user', () {
    testWidgets('restored session goes straight home', (tester) async {
      final accounts = _readyAccount();
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: accounts,
      );
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(accounts.calls, ['loadAccount:user-1']);
    });

    testWidgets('restores the last mode used on this phone', (tester) async {
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: _readyAccount(
          roles: {AppRole.farmer, AppRole.serviceProvider},
        ),
        savedPreferences: {
          ActiveRoleStore.keyFor('user-1'): AppRole.serviceProvider.code,
        },
      );
      expect(find.text(en.homeProviderMode), findsOneWidget);
    });

    testWidgets('expired session returns to the farmer home', (tester) async {
      final auth = FakeAuthRepository(initial: _signedIn);
      await startTestApp(tester, auth: auth, accounts: _readyAccount());
      auth.emit(const SignedOut());
      await tester.pumpAndSettle();
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
    });

    testWidgets('account load failure: Retry works', (tester) async {
      final accounts = _readyAccount()
        ..nextError = const NoConnectionException();
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: accounts,
      );
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text(en.errorNoConnection), findsOneWidget);
      await tapVisible(tester, find.text(en.commonRetry));
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('account load failure: Log out works', (tester) async {
      final auth = FakeAuthRepository(initial: _signedIn);
      final accounts = _readyAccount()..nextError = const ServerException();
      await startTestApp(tester, auth: auth, accounts: accounts);
      await tapVisible(tester, find.text(en.signOutButton));
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
    });

    testWidgets('add the second role from the account screen', (tester) async {
      final accounts = _readyAccount();
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: accounts,
      );
      await tapVisible(tester, find.byTooltip(en.accountTitle));
      await tapVisible(
        tester,
        find.text(en.accountAddRole(en.roleServiceProvider)),
      );
      expect(accounts.roles, {AppRole.farmer, AppRole.serviceProvider});
      expect(
        find.text(en.accountRoleAdded(en.roleServiceProvider)),
        findsOneWidget,
      );
      // Both modes can now be chosen.
      expect(find.text(en.accountActiveMode), findsOneWidget);
    });

    testWidgets('edit profile from the account screen', (tester) async {
      final accounts = _readyAccount();
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: accounts,
      );
      await tapVisible(tester, find.byTooltip(en.accountTitle));
      await tapVisible(tester, find.text(en.accountEditProfile));
      expect(find.byType(ProfileFormScreen), findsOneWidget);
      await tester.enterText(_field(en.profileNameLabel), 'Ramesh Patil');
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.commonSave),
      );
      expect(accounts.displayName, 'Ramesh Patil');
      expect(find.byType(AccountScreen), findsOneWidget);
      expect(find.text(en.profileSaved), findsOneWidget);
    });
  });

  group('Marathi', () {
    testWidgets('Marathi phone shows the login screen in Marathi', (
      tester,
    ) async {
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        phoneLocale: const Locale('mr', 'IN'),
      );
      await openLogin(tester);
      expect(find.text(mr.loginTitle), findsOneWidget);
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, mr.loginButton),
      );
      expect(find.text(mr.validationEmailRequired), findsOneWidget);
    });

    testWidgets('language switch on the login screen is remembered', (
      tester,
    ) async {
      final preferences = await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
      );
      await openLogin(tester);
      await tapVisible(tester, find.byTooltip(en.languageSwitchTooltip));
      await tapVisible(
        tester,
        find.widgetWithText(CheckedPopupMenuItem<String>, mr.languageMarathi),
      );
      expect(find.text(mr.loginTitle), findsOneWidget);
      expect(preferences.getString('agriconnect.locale'), 'mr');
    });

    testWidgets('profile language is applied on a phone with no choice yet', (
      tester,
    ) async {
      final accounts = _readyAccount()..preferredLanguage = AppLanguage.mr;
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: accounts,
      );
      expect(find.text(mr.homeFarmerMode), findsOneWidget);
    });

    testWidgets('full onboarding in Marathi', (tester) async {
      final accounts = FakeAccountRepository();
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: accounts,
        phoneLocale: const Locale('mr', 'IN'),
      );
      await tester.enterText(_field(mr.profileNameLabel), 'रमेश पाटील');
      await tapVisible(tester, find.byType(DropdownButtonFormField<District>));
      await tester.tap(find.text(mr.districtSatara).last);
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, mr.profileSaveButton),
      );
      expect(accounts.displayName, 'रमेश पाटील');
      expect(accounts.preferredLanguage, AppLanguage.mr);
      await tapVisible(tester, find.text(mr.roleFarmer));
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, mr.chooseRoleButton),
      );
      expect(find.text(mr.homeFarmerMode), findsOneWidget);
      expect(find.text(mr.homeWelcome('रमेश पाटील')), findsOneWidget);
    });
  });
}

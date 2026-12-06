import 'package:agriconnect/core/formatting/formatters.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/account/presentation/account_screen.dart';
import 'package:agriconnect/features/account/presentation/home_screen.dart';
import 'package:agriconnect/features/account/presentation/profile_form_screen.dart';
import 'package:agriconnect/features/auth/application/auth_providers.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:agriconnect/features/auth/presentation/login_screen.dart';
import 'package:agriconnect/features/auth/presentation/reset_password_screen.dart';
import 'package:agriconnect/features/discovery/presentation/farmer_home_screen.dart';
import 'package:agriconnect/features/discovery/presentation/service_list_screen.dart';
import 'package:agriconnect/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_repositories.dart';

// Account screens opened from the public farmer home (/browse) must close
// when the user signs out or the session ends. The router's redirect only
// sees the bottom screen of a pushed stack, which is public there.

const _signedIn = SignedIn(userId: 'user-1', email: 'farmer@example.com');

FakeAccountRepository _ready() => FakeAccountRepository(
  displayName: 'Ramesh',
  district: District.sangli,
  preferredLanguage: AppLanguage.en,
  roles: {AppRole.farmer},
);

GoRouter _router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).last));

String _location(WidgetTester tester) =>
    _router(tester).routerDelegate.currentConfiguration.last.matchedLocation;

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 4800);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(configureWesternDigits);

  final en = lookupAppLocalizations(const Locale('en'));

  /// Signed in, on the farmer home at /browse, with Account open on top.
  Future<FakeAuthRepository> openAccountFromBrowse(WidgetTester tester) async {
    _useTallScreen(tester);
    final auth = FakeAuthRepository(initial: _signedIn);
    await startTestApp(tester, auth: auth, accounts: _ready());
    expect(find.byType(HomeScreen), findsOneWidget);
    _router(tester).go('/browse');
    await tester.pumpAndSettle();
    expect(find.byType(FarmerHomeScreen), findsOneWidget);
    await tapVisible(tester, find.byTooltip(en.accountTitle));
    expect(find.byType(AccountScreen), findsOneWidget);
    expect(_location(tester), '/account');
    return auth;
  }

  Future<void> openEditProfile(WidgetTester tester) async {
    await tapVisible(tester, find.text(en.accountEditProfile));
    expect(find.byType(ProfileFormScreen), findsOneWidget);
    expect(_location(tester), '/account/edit-profile');
  }

  void expectFarmerHomeOnly(WidgetTester tester) {
    expect(find.byType(FarmerHomeScreen), findsOneWidget);
    expect(find.byType(AccountScreen), findsNothing);
    expect(find.byType(ProfileFormScreen), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(_location(tester), '/browse');
    // Signed out: the farmer home offers login again.
    expect(find.text(en.browseLogInButton), findsOneWidget);
  }

  group('account opened from /browse', () {
    testWidgets('sign out -> farmer home', (tester) async {
      final auth = await openAccountFromBrowse(tester);
      await tapVisible(tester, find.text(en.signOutButton));
      expect(auth.calls, contains('signOut'));
      expectFarmerHomeOnly(tester);
    });

    testWidgets('session expires -> farmer home', (tester) async {
      final auth = await openAccountFromBrowse(tester);
      auth.emit(const SignedOut());
      await tester.pumpAndSettle();
      expectFarmerHomeOnly(tester);
    });

    testWidgets('edit profile open, sign out -> farmer home', (tester) async {
      await openAccountFromBrowse(tester);
      await openEditProfile(tester);
      // Edit profile has no sign-out button: sign out as the app does.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ProfileFormScreen)),
      );
      await container.read(authStatusProvider.notifier).signOut();
      await tester.pumpAndSettle();
      expectFarmerHomeOnly(tester);
    });

    testWidgets('edit profile open, session expires -> farmer home', (
      tester,
    ) async {
      final auth = await openAccountFromBrowse(tester);
      await openEditProfile(tester);
      auth.emit(const SignedOut());
      await tester.pumpAndSettle();
      expectFarmerHomeOnly(tester);
    });

    testWidgets('back works normally while signed in', (tester) async {
      await openAccountFromBrowse(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
      expect(find.byType(AccountScreen), findsNothing);
    });

    testWidgets('after signing out, logging in again works', (tester) async {
      final auth = await openAccountFromBrowse(tester);
      await tapVisible(tester, find.text(en.signOutButton));
      expectFarmerHomeOnly(tester);
      await openLogin(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, en.authEmailLabel),
        'farmer@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, en.authPasswordLabel),
        'shetkari1',
      );
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.loginButton),
      );
      expect(auth.calls, contains('signIn:farmer@example.com'));
      // Logged in from the farmer home itself: the home screen.
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  group('unchanged behaviour', () {
    testWidgets('public browsing stays open when the session ends', (
      tester,
    ) async {
      _useTallScreen(tester);
      final auth = FakeAuthRepository(initial: _signedIn);
      await startTestApp(tester, auth: auth, accounts: _ready());
      _router(tester).go('/browse');
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(en.categoryConsultants));
      expect(find.byType(ServiceListScreen), findsOneWidget);
      auth.emit(const SignedOut());
      await tester.pumpAndSettle();
      // Still on the public list, which is not left or replaced.
      expect(find.byType(ServiceListScreen), findsOneWidget);
      expect(_location(tester), '/browse/category/consultants');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
    });

    testWidgets('signed-out browsing and login screens still open', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
      );
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
      await tapVisible(tester, find.text(en.categoryDroneSpraying));
      expect(find.byType(ServiceListScreen), findsOneWidget);
      await openLogin(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      await tapVisible(tester, find.text(en.loginCreateAccount));
      expect(_location(tester), '/register');
    });

    testWidgets('a password reset still takes over from Account on /browse', (
      tester,
    ) async {
      final auth = await openAccountFromBrowse(tester);
      auth.emit(const RecoveringPassword(userId: 'user-1'));
      await tester.pumpAndSettle();
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      expect(find.byType(AccountScreen), findsNothing);
      // Browsing stays locked during the reset.
      _router(tester).go('/browse');
      await tester.pumpAndSettle();
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
    });

    testWidgets('onboarding is still enforced after signing in', (
      tester,
    ) async {
      _useTallScreen(tester);
      final auth = FakeAuthRepository();
      await startTestApp(tester, auth: auth, accounts: FakeAccountRepository());
      auth.emit(_signedIn);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileFormScreen), findsOneWidget);
      _router(tester).go('/browse');
      await tester.pumpAndSettle();
      expect(find.byType(ProfileFormScreen), findsOneWidget);
    });
  });
}

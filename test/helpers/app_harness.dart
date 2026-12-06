import 'package:agriconnect/app/app.dart';
import 'package:agriconnect/features/account/application/account_providers.dart';
import 'package:agriconnect/features/auth/application/auth_providers.dart';
import 'package:agriconnect/features/discovery/application/discovery_providers.dart';
import 'package:agriconnect/features/discovery/presentation/widgets/login_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_repositories.dart';

/// Starts the real app (router, screens, providers) with in-memory
/// repositories instead of Supabase.
///
/// [savedSecure] simulates values in encrypted storage (such as the chosen
/// location). [demoCatalog] lets the app show the demo catalogue, as a
/// debug build started with the demo flag would.
Future<SharedPreferences> startTestApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  required FakeAccountRepository accounts,
  Locale phoneLocale = const Locale('en', 'IN'),
  double textScale = 1.0,
  Map<String, Object> savedPreferences = const {},
  Map<String, String> savedSecure = const {},
  bool demoCatalog = false,
  List<Override> overrides = const [],
}) async {
  tester.platformDispatcher.localesTestValue = [phoneLocale];
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.setMockInitialValues(savedPreferences);
  FlutterSecureStorage.setMockInitialValues({...savedSecure});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    buildAppRoot(
      preferences: preferences,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        accountRepositoryProvider.overrideWithValue(accounts),
        demoCatalogEnabledProvider.overrideWithValue(demoCatalog),
        ...overrides,
      ],
    ),
  );
  await tester.pumpAndSettle();
  return preferences;
}

/// Taps [finder] after scrolling it into view.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Opens the login screen from a browse screen, as a signed-out user does
/// (the app starts on the farmer home).
Future<void> openLogin(WidgetTester tester) =>
    tapVisible(tester, find.byType(LoginAction));

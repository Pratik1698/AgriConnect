import 'package:agriconnect/app/app.dart';
import 'package:agriconnect/features/account/application/account_providers.dart';
import 'package:agriconnect/features/auth/application/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_repositories.dart';

/// Starts the real app (router, screens, providers) with in-memory
/// repositories instead of Supabase.
Future<SharedPreferences> startTestApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  required FakeAccountRepository accounts,
  Locale phoneLocale = const Locale('en', 'IN'),
  double textScale = 1.0,
  Map<String, Object> savedPreferences = const {},
}) async {
  tester.platformDispatcher.localesTestValue = [phoneLocale];
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.setMockInitialValues(savedPreferences);
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    buildAppRoot(
      preferences: preferences,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        accountRepositoryProvider.overrideWithValue(accounts),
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

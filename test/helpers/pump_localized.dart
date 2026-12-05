import 'package:agriconnect/app/theme.dart';
import 'package:agriconnect/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Matches any Devanagari digit (० to ९).
final RegExp devanagariDigit = RegExp('[०-९]');

/// Shows [child] inside a localized MaterialApp with the app theme.
///
/// [locale] picks the language and [textScale] simulates the phone's font
/// size setting (2.0 = 200%).
Future<void> pumpLocalized(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
  double textScale = 1.0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: buildAppTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(body: child),
    ),
  );
  // Let the localization delegates finish loading.
  await tester.pump();
}

/// Simulates a small low-end phone screen: 360 x 640 logical pixels.
void useSmallPhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

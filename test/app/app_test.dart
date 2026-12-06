import 'package:agriconnect/app/app.dart';
import 'package:agriconnect/app/placeholder_home_screen.dart';
import 'package:agriconnect/core/formatting/formatters.dart';
import 'package:agriconnect/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/pump_localized.dart';

/// Starts the real app root, without a backend, with the phone set to
/// [deviceLocales]. [savedPreferences] simulates settings stored on the
/// phone.
Future<void> _startApp(
  WidgetTester tester,
  List<Locale> deviceLocales, {
  double textScale = 1.0,
  Map<String, Object> savedPreferences = const {},
}) async {
  tester.platformDispatcher.localesTestValue = deviceLocales;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.setMockInitialValues(savedPreferences);
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(buildAppRoot(preferences: preferences));
  await tester.pump();
}

void main() {
  // Same order as main.dart: must run before Flutter loads its Marathi
  // localizations, because Flutter caches them.
  setUpAll(configureWesternDigits);

  final en = lookupAppLocalizations(const Locale('en'));
  final mr = lookupAppLocalizations(const Locale('mr'));

  group('language chosen from the phone', () {
    testWidgets('English phone -> English', (tester) async {
      await _startApp(tester, const [Locale('en', 'IN')]);
      expect(find.text(en.appTitle), findsOneWidget);
      expect(find.text(en.appTagline), findsOneWidget);
    });

    testWidgets('Marathi phone -> Marathi', (tester) async {
      await _startApp(tester, const [Locale('mr', 'IN')]);
      expect(find.text(mr.appTitle), findsOneWidget);
      expect(find.text(mr.appTagline), findsOneWidget);
    });

    testWidgets('Other language (Hindi) -> Marathi', (tester) async {
      await _startApp(tester, const [Locale('hi', 'IN'), Locale('en')]);
      expect(find.text(mr.appTitle), findsOneWidget);
    });
  });

  group('language chosen in the app', () {
    testWidgets('saved Marathi choice wins over an English phone', (
      tester,
    ) async {
      await _startApp(
        tester,
        const [Locale('en', 'IN')],
        savedPreferences: {'agriconnect.locale': 'mr'},
      );
      expect(find.text(mr.appTitle), findsOneWidget);
    });

    testWidgets('saved English choice wins over a Marathi phone', (
      tester,
    ) async {
      await _startApp(
        tester,
        const [Locale('mr', 'IN')],
        savedPreferences: {'agriconnect.locale': 'en'},
      );
      expect(find.text(en.appTitle), findsOneWidget);
    });

    testWidgets('an unknown saved value is ignored', (tester) async {
      await _startApp(
        tester,
        const [Locale('en', 'IN')],
        savedPreferences: {'agriconnect.locale': 'xx'},
      );
      expect(find.text(en.appTitle), findsOneWidget);
    });
  });

  group('resolveAppLocale', () {
    test('handles missing device locales', () {
      expect(resolveAppLocale(null, const []), const Locale('mr'));
      expect(resolveAppLocale(const [], const []), const Locale('mr'));
    });
  });

  group('no overflow on a small phone at 200% text', () {
    for (final locale in const [Locale('en'), Locale('mr')]) {
      testWidgets(locale.languageCode, (tester) async {
        useSmallPhoneScreen(tester);
        await _startApp(tester, [locale], textScale: 2.0);
        expect(find.byType(PlaceholderHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Flutter built-in Marathi formatting', () {
    late MaterialLocalizations material;

    Future<void> loadMarathi(WidgetTester tester) async {
      await _startApp(tester, const [Locale('mr')]);
      material = MaterialLocalizations.of(
        tester.element(find.byType(PlaceholderHomeScreen)),
      );
    }

    testWidgets('dates use Western digits (e.g. date picker)', (tester) async {
      await loadMarathi(tester);
      final date = DateTime(2026, 12, 5);
      for (final text in [
        material.formatMediumDate(date),
        material.formatFullDate(date),
        material.formatYear(date),
      ]) {
        expect(text, isNot(contains(devanagariDigit)), reason: text);
      }
      expect(material.formatYear(date), '2026');
    });

    // KNOWN LIMITATION, to be fixed in Phase 5 (request form time picker).
    // Flutter formats numbers and times with intl's Marathi number symbols,
    // which have no Western-digit switch. This test records the current
    // behaviour; when it starts failing, the limitation is gone.
    testWidgets('KNOWN LIMITATION: numbers and times still use Devanagari', (
      tester,
    ) async {
      await loadMarathi(tester);
      const time = TimeOfDay(hour: 9, minute: 30);
      expect(material.formatDecimal(1234), contains(devanagariDigit));
      expect(material.formatTimeOfDay(time), contains(devanagariDigit));
      expect(material.formatHour(time), contains(devanagariDigit));
    });
  });
}

import 'package:agriconnect/core/formatting/formatters.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../helpers/pump_localized.dart';

void main() {
  const en = Locale('en');
  const mr = Locale('mr');
  final date = DateTime(2026, 12, 5, 9, 30);

  setUpAll(() async {
    configureWesternDigits();
    // In the app, Flutter's localization delegates load date data. Plain
    // unit tests have to load it themselves.
    await initializeDateFormatting('en');
    await initializeDateFormatting('mr');
  });

  group('control: intl really uses Devanagari digits for Marathi', () {
    // These prove the tests below can detect the problem they guard against.
    test('NumberFormat for mr', () {
      expect(NumberFormat.decimalPattern('mr').format(12), '१२');
    });

    test('DateFormat for mr with native digits on', () {
      final format = DateFormat.y('mr')..useNativeDigits = true;
      expect(format.format(date), contains(devanagariDigit));
    });
  });

  group('formatRupees', () {
    test('uses Indian grouping and Western digits', () {
      expect(formatRupees(125000), '₹1,25,000');
      expect(formatRupees(1500), '₹1,500');
      expect(formatRupees(0), '₹0');
    });
  });

  group('formatDecimal', () {
    test('formats areas and large numbers', () {
      expect(formatDecimal(2.5), '2.5');
      expect(formatDecimal(1250), '1,250');
      expect(formatDecimal(1234567.891), '12,34,567.89');
      expect(formatDecimal(3.14159, maxDecimals: 1), '3.1');
    });
  });

  group('formatDate', () {
    test('English', () {
      expect(formatDate(date, en), 'Dec 5, 2026');
    });

    test('Marathi has Marathi month names and Western digits', () {
      final result = formatDate(date, mr);
      expect(result, isNot(contains(devanagariDigit)));
      expect(result, contains('5'));
      expect(result, contains('2026'));
      expect(result, contains(RegExp('[ऀ-ॿ]')));
    });
  });

  group('formatTime', () {
    test('English', () {
      expect(formatTime(date, en), contains('9:30'));
    });

    test('Marathi uses Western digits', () {
      final result = formatTime(date, mr);
      expect(result, isNot(contains(devanagariDigit)));
      expect(result, contains('9:30'));
    });
  });

  test('configureWesternDigits makes new Marathi DateFormats use 0-9', () {
    // No explicit useNativeDigits here: this is how Flutter's own Marathi
    // localizations create their date formats.
    expect(
      DateFormat.yMMMd('mr').format(date),
      isNot(contains(devanagariDigit)),
    );
  });
}

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// All number and date formatting for display goes through this file.
///
/// Product rule: Western digits (0-9) in both English and Marathi.
/// The `intl` package uses Devanagari digits for the `mr` locale by default,
/// so numbers are always formatted with `en_IN` (Western digits, Indian
/// grouping such as 1,25,000), and Marathi dates have native digits turned off
/// by [configureWesternDigits].

/// Locale used for every number, whatever the UI language.
const String _numberLocale = 'en_IN';

/// Makes every `DateFormat` created for Marathi use Western digits,
/// including the ones Flutter's built-in Marathi localizations create.
///
/// Must be called once at startup, before the first frame.
void configureWesternDigits() {
  DateFormat.useNativeDigitsByDefaultFor('mr', false);
}

/// Formats whole rupees, for example `₹1,25,000`.
String formatRupees(int rupees) {
  return NumberFormat.currency(
    locale: _numberLocale,
    symbol: '₹',
    decimalDigits: 0,
  ).format(rupees);
}

/// Formats a number such as an area, with up to [maxDecimals] decimals,
/// for example `2.5` or `1,250`.
String formatDecimal(num value, {int maxDecimals = 2}) {
  final format = NumberFormat.decimalPattern(_numberLocale)
    ..maximumFractionDigits = maxDecimals;
  return format.format(value);
}

/// Formats a date with month names in the UI language and Western digits,
/// for example `Dec 5, 2026` in English.
///
/// Date data for a locale is loaded by Flutter's localization delegates, so
/// call this from widgets inside the app (tests must load it themselves).
String formatDate(DateTime date, Locale locale) {
  return (DateFormat.yMMMd(
    locale.toLanguageTag(),
  )..useNativeDigits = false).format(date);
}

/// Formats a time of day, for example `9:30 AM`, with Western digits.
String formatTime(DateTime time, Locale locale) {
  return (DateFormat.jm(
    locale.toLanguageTag(),
  )..useNativeDigits = false).format(time);
}

import 'package:flutter/foundation.dart';

/// Text supplied in English and, where available, Marathi.
///
/// Used for content that comes from data (place names, listings), not for
/// fixed app text, which lives in the ARB files.
///
/// English is required. Marathi is optional: when it is missing, English is
/// shown. A translation is never generated or guessed.
@immutable
final class LocalizedText {
  /// Throws [ArgumentError] if [en] is blank. A blank [mr] counts as missing.
  LocalizedText({required String en, String? mr})
    : en = _required(en),
      mr = _optional(mr);

  /// English text, trimmed and never empty.
  final String en;

  /// Marathi text, trimmed, or null when not supplied.
  final String? mr;

  bool get hasMarathi => mr != null;

  /// The text for [languageCode] (`en` or `mr`). Falls back to English for
  /// Marathi when no Marathi text was supplied, and for any other language.
  String resolve(String languageCode) => languageCode == 'mr' ? (mr ?? en) : en;

  /// Every supplied version of the text (English first).
  Iterable<String> get all => [en, ?mr];

  static String _required(String value) {
    final text = value.trim();
    if (text.isEmpty) {
      throw ArgumentError.value(value, 'en', 'English text is required');
    }
    return text;
  }

  static String? _optional(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  @override
  bool operator ==(Object other) =>
      other is LocalizedText && other.en == en && other.mr == mr;

  @override
  int get hashCode => Object.hash(en, mr);

  @override
  String toString() => 'LocalizedText(en: $en, mr: $mr)';
}

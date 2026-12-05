import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _readArb(String fileName) {
  final text = File('lib/l10n/$fileName').readAsStringSync();
  return jsonDecode(text) as Map<String, dynamic>;
}

/// Message keys only (no `@@locale` or `@key` metadata entries).
Set<String> _messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

/// Placeholder names used inside a message, e.g. `{count}` -> `count`.
Set<String> _placeholdersIn(String message) =>
    RegExp(r'\{(\w+)[,}]')
        .allMatches(message)
        .map((match) => match.group(1)!)
        .toSet();

void main() {
  final en = _readArb('app_en.arb');
  final mr = _readArb('app_mr.arb');

  test('locales are declared correctly', () {
    expect(en['@@locale'], 'en');
    expect(mr['@@locale'], 'mr');
  });

  test('English and Marathi have exactly the same message keys', () {
    expect(_messageKeys(mr), _messageKeys(en));
  });

  test('no message is empty', () {
    for (final arb in [en, mr]) {
      for (final key in _messageKeys(arb)) {
        expect(
          (arb[key] as String).trim(),
          isNotEmpty,
          reason: '"$key" is empty in ${arb['@@locale']}',
        );
      }
    }
  });

  test('every English message has a description for translators', () {
    for (final key in _messageKeys(en)) {
      final meta = en['@$key'];
      expect(meta, isA<Map<String, dynamic>>(), reason: '"@$key" missing');
      final description = (meta as Map<String, dynamic>)['description'];
      expect(
        description,
        isA<String>().having((d) => d.trim(), 'trimmed', isNotEmpty),
        reason: '"@$key" has no description',
      );
    }
  });

  test('both languages use the same placeholders in each message', () {
    for (final key in _messageKeys(en)) {
      expect(
        _placeholdersIn(mr[key] as String),
        _placeholdersIn(en[key] as String),
        reason: 'Placeholder mismatch in "$key"',
      );
    }
  });

  test('no placeholder is formatted inside ARB (Western-digit rule)', () {
    // gen-l10n would format these with the Marathi locale, which produces
    // Devanagari digits. Screens must pass pre-formatted strings instead.
    for (final key in _messageKeys(en)) {
      final meta = en['@$key'] as Map<String, dynamic>;
      final placeholders =
          (meta['placeholders'] as Map<String, dynamic>?) ?? const {};
      placeholders.forEach((name, value) {
        final options = value as Map<String, dynamic>;
        expect(
          options.containsKey('format'),
          isFalse,
          reason: '"$key" formats placeholder "$name" inside ARB',
        );
        expect(
          options['type'],
          isNot(anyOf('DateTime', 'double', 'num')),
          reason: '"$key" placeholder "$name" must be String or int',
        );
      });
    }
  });
}

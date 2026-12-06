import 'package:agriconnect/core/text/localized_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalizedText', () {
    test('resolves Marathi when supplied', () {
      final text = LocalizedText(en: 'Tractor', mr: 'ट्रॅक्टर');
      expect(text.resolve('mr'), 'ट्रॅक्टर');
      expect(text.resolve('en'), 'Tractor');
      expect(text.hasMarathi, isTrue);
    });

    test('falls back to English when Marathi is missing, never invents', () {
      final text = LocalizedText(en: 'Tractor');
      expect(text.resolve('mr'), 'Tractor');
      expect(text.mr, isNull);
      expect(text.hasMarathi, isFalse);
    });

    test('other languages get English', () {
      expect(LocalizedText(en: 'A', mr: 'अ').resolve('hi'), 'A');
    });

    test('trims text; blank Marathi counts as missing', () {
      final text = LocalizedText(en: '  Tractor ', mr: '   ');
      expect(text.en, 'Tractor');
      expect(text.mr, isNull);
    });

    test('English is required', () {
      expect(() => LocalizedText(en: ''), throwsArgumentError);
      expect(() => LocalizedText(en: '   ', mr: 'अ'), throwsArgumentError);
    });

    test('all lists English first, then Marathi if present', () {
      expect(LocalizedText(en: 'A', mr: 'अ').all, ['A', 'अ']);
      expect(LocalizedText(en: 'A').all, ['A']);
    });

    test('value equality', () {
      expect(
        LocalizedText(en: 'A', mr: 'अ'),
        LocalizedText(en: ' A', mr: 'अ '),
      );
      expect(
        LocalizedText(en: 'A', mr: 'अ').hashCode,
        LocalizedText(en: 'A', mr: 'अ').hashCode,
      );
      expect(LocalizedText(en: 'A'), isNot(LocalizedText(en: 'A', mr: 'अ')));
    });
  });
}

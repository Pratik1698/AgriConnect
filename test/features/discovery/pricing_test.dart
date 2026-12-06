import 'package:agriconnect/features/discovery/domain/pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PriceUnit', () {
    test('the approved units', () {
      expect(PriceUnit.values, [
        PriceUnit.perHour,
        PriceUnit.perAcre,
        PriceUnit.perDay,
        PriceUnit.perVisit,
        PriceUnit.onRequest,
      ]);
    });

    test('only "on request" has no amount', () {
      for (final unit in PriceUnit.values) {
        expect(unit.hasAmount, unit != PriceUnit.onRequest, reason: unit.name);
      }
    });
  });

  group('Pricing.fixed', () {
    test('keeps amount, unit and illustrative flag', () {
      final pricing = Pricing.fixed(
        rupees: 1200,
        unit: PriceUnit.perAcre,
        isIllustrative: true,
      );
      expect(pricing.amountRupees, 1200);
      expect(pricing.unit, PriceUnit.perAcre);
      expect(pricing.isIllustrative, isTrue);
    });

    test('accepts the bounds 1 and the 7-digit maximum', () {
      expect(
        Pricing.fixed(
          rupees: 1,
          unit: PriceUnit.perHour,
          isIllustrative: false,
        ).amountRupees,
        1,
      );
      expect(
        Pricing.fixed(
          rupees: maxPriceRupees,
          unit: PriceUnit.perDay,
          isIllustrative: false,
        ).amountRupees,
        9999999,
      );
    });

    test('rejects zero, negative and too-large amounts', () {
      for (final rupees in [0, -1, maxPriceRupees + 1]) {
        expect(
          () => Pricing.fixed(
            rupees: rupees,
            unit: PriceUnit.perHour,
            isIllustrative: false,
          ),
          throwsArgumentError,
          reason: '$rupees',
        );
      }
    });

    test('cannot use the "on request" unit', () {
      expect(
        () => Pricing.fixed(
          rupees: 100,
          unit: PriceUnit.onRequest,
          isIllustrative: false,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Pricing.onRequest', () {
    test('has no amount at all (never ₹0)', () {
      const pricing = Pricing.onRequest(isIllustrative: true);
      expect(pricing.amountRupees, isNull);
      expect(pricing.unit, PriceUnit.onRequest);
      expect(pricing.unit.hasAmount, isFalse);
    });
  });

  test('value equality', () {
    expect(
      Pricing.fixed(rupees: 5, unit: PriceUnit.perDay, isIllustrative: true),
      Pricing.fixed(rupees: 5, unit: PriceUnit.perDay, isIllustrative: true),
    );
    expect(
      Pricing.fixed(rupees: 5, unit: PriceUnit.perDay, isIllustrative: true),
      isNot(
        Pricing.fixed(rupees: 5, unit: PriceUnit.perDay, isIllustrative: false),
      ),
    );
    expect(
      const Pricing.onRequest(isIllustrative: true),
      const Pricing.onRequest(isIllustrative: true),
    );
  });
}

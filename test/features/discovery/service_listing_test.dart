import 'package:agriconnect/core/text/localized_text.dart';
import 'package:agriconnect/features/discovery/domain/pricing.dart';
import 'package:agriconnect/features/discovery/domain/service_category.dart';
import 'package:agriconnect/features/discovery/domain/service_listing.dart';
import 'package:flutter_test/flutter_test.dart';

ServiceListing _listing({
  String id = 'listing-1',
  Iterable<String> areas = const ['district-a'],
  Pricing? pricing,
  bool isDemo = true,
  LocalizedText? availability,
}) => ServiceListing(
  id: id,
  category: ServiceCategory.machineryRental,
  title: LocalizedText(en: 'Test listing'),
  description: LocalizedText(en: 'Test description'),
  provider: ProviderSummary(
    id: 'provider-1',
    displayName: LocalizedText(en: 'Test provider'),
  ),
  areasServed: areas,
  pricing:
      pricing ??
      Pricing.fixed(rupees: 100, unit: PriceUnit.perHour, isIllustrative: true),
  isDemo: isDemo,
  availability: availability,
);

void main() {
  group('VerificationStatus', () {
    test('has no value that could claim verification', () {
      expect(VerificationStatus.values, [VerificationStatus.notVerified]);
    });
  });

  group('ProviderSummary', () {
    test('rejects malformed ids', () {
      for (final id in [
        '',
        'Provider',
        'a b',
        'x' * (maxListingIdLength + 1),
      ]) {
        expect(
          () => ProviderSummary(
            id: id,
            displayName: LocalizedText(en: 'P'),
          ),
          throwsArgumentError,
          reason: id,
        );
      }
    });
  });

  group('ServiceListing', () {
    test('defaults: not verified, no availability', () {
      final listing = _listing();
      expect(listing.verification, VerificationStatus.notVerified);
      expect(listing.availability, isNull);
      expect(listing.isDemo, isTrue);
    });

    test('keeps supplied availability', () {
      final availability = LocalizedText(en: 'Weekdays');
      expect(_listing(availability: availability).availability, availability);
    });

    test('areas served are de-duplicated and read-only', () {
      final listing = _listing(areas: ['district-a', 'district-a', 'pune']);
      expect(listing.areasServed, {'district-a', 'pune'});
      expect(() => listing.areasServed.add('x'), throwsUnsupportedError);
    });

    test('needs at least one well-formed area', () {
      expect(() => _listing(areas: const []), throwsArgumentError);
      expect(() => _listing(areas: const ['Pune']), throwsArgumentError);
    });

    test('rejects a malformed id', () {
      expect(() => _listing(id: 'Listing 1'), throwsArgumentError);
    });

    test('a demo listing must have an illustrative price', () {
      expect(
        () => _listing(
          pricing: Pricing.fixed(
            rupees: 100,
            unit: PriceUnit.perHour,
            isIllustrative: false,
          ),
        ),
        throwsArgumentError,
      );
      expect(
        () => _listing(pricing: const Pricing.onRequest(isIllustrative: false)),
        throwsArgumentError,
      );
    });

    test('a real listing may have a real price', () {
      final listing = _listing(
        isDemo: false,
        pricing: Pricing.fixed(
          rupees: 100,
          unit: PriceUnit.perHour,
          isIllustrative: false,
        ),
      );
      expect(listing.isDemo, isFalse);
      expect(listing.pricing.isIllustrative, isFalse);
    });

    test('value equality ignores area order', () {
      expect(_listing(areas: ['a', 'b']), _listing(areas: ['b', 'a']));
      expect(
        _listing(areas: ['a', 'b']).hashCode,
        _listing(areas: ['b', 'a']).hashCode,
      );
      expect(_listing(), isNot(_listing(id: 'listing-2')));
    });
  });
}

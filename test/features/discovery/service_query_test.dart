import 'package:agriconnect/core/text/localized_text.dart';
import 'package:agriconnect/features/discovery/domain/pricing.dart';
import 'package:agriconnect/features/discovery/domain/service_category.dart';
import 'package:agriconnect/features/discovery/domain/service_listing.dart';
import 'package:agriconnect/features/discovery/domain/service_query.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/location_fixture.dart';

// Made-up listings for tests only, placed in the made-up test places.
ServiceListing _listing(
  String id, {
  ServiceCategory category = ServiceCategory.machineryRental,
  required String title,
  String? titleMr,
  String description = 'Test description',
  String provider = 'Test provider',
  required String area,
  required Pricing pricing,
}) => ServiceListing(
  id: id,
  category: category,
  title: LocalizedText(en: title, mr: titleMr),
  description: LocalizedText(en: description),
  provider: ProviderSummary(
    id: 'provider-$id',
    displayName: LocalizedText(en: provider),
  ),
  areasServed: [area],
  pricing: pricing,
  isDemo: true,
);

Pricing _fixed(int rupees, PriceUnit unit) =>
    Pricing.fixed(rupees: rupees, unit: unit, isIllustrative: true);

final _m1 = _listing(
  'm1',
  title: 'Tractor rental',
  titleMr: 'ट्रॅक्टर भाडे',
  provider: 'Alpha provider',
  area: 'district-a',
  pricing: _fixed(800, PriceUnit.perHour),
);
final _m2 = _listing(
  'm2',
  title: 'Harvester rental',
  description: 'Combine harvester for wheat',
  provider: 'Beta provider',
  area: 'taluka-a1',
  pricing: _fixed(1500, PriceUnit.perAcre),
);
final _m3 = _listing(
  'm3',
  title: 'Rotavator',
  provider: 'Gamma provider',
  area: 'district-b',
  pricing: _fixed(500, PriceUnit.perHour),
);
final _m4 = _listing(
  'm4',
  title: 'Sprayer pump',
  area: 'village-a1x',
  pricing: const Pricing.onRequest(isIllustrative: true),
);
final _m5 = _listing(
  'm5',
  title: 'Tractor with trolley',
  area: 'district-a',
  pricing: _fixed(800, PriceUnit.perHour),
);
final _c1 = _listing(
  'c1',
  category: ServiceCategory.consultants,
  title: 'Soil testing advice',
  area: 'district-a',
  pricing: _fixed(300, PriceUnit.perVisit),
);

final _all = [_m1, _m2, _m3, _m4, _m5, _c1];

void main() {
  final areas = testHierarchy();

  ServiceQuery query({
    String text = '',
    String? area,
    PriceUnit? unit,
    PriceRange? range,
    ServiceSort sort = ServiceSort.relevance,
  }) => ServiceQuery(
    category: ServiceCategory.machineryRental,
    text: text,
    areaCode: area,
    priceUnit: unit,
    priceRange: range,
    sort: sort,
  );

  List<String> ids(ServiceQuery q) =>
      q.apply(_all, areas).map((l) => l.id).toList();

  group('normalizeSearchText', () {
    test('lowercases, collapses whitespace and trims', () {
      expect(normalizeSearchText('  Tractor \t\n RENTAL  '), 'tractor rental');
    });

    test('removes zero-width joiners used by Marathi keyboards', () {
      expect(normalizeSearchText('र\u200Dया'), 'रया');
      expect(normalizeSearchText('a\u200Cb'), 'ab');
    });

    test('removes exactly U+200C and U+200D (written as escapes)', () {
      expect(normalizeSearchText('a\u200Cb\u200Dc'), 'abc');
      expect(normalizeSearchText('र्\u200Dय'), 'र्य');
      // Other characters, including the Devanagari virama, stay.
      expect(normalizeSearchText('र्य'), 'र्य');
      expect(normalizeSearchText('a\u200Bb'), 'a\u200Bb');
    });

    test('keeps Marathi text', () {
      expect(normalizeSearchText(' ट्रॅक्टर '), 'ट्रॅक्टर');
    });
  });

  group('category', () {
    test('only listings of the query category', () {
      expect(ids(query()), ['m1', 'm2', 'm3', 'm4', 'm5']);
      expect(
        ServiceQuery(category: ServiceCategory.consultants)
            .apply(_all, areas)
            .map((l) => l.id),
        ['c1'],
      );
      expect(
        ServiceQuery(category: ServiceCategory.droneSpraying)
            .apply(_all, areas),
        isEmpty,
      );
    });
  });

  group('text search', () {
    test('case-insensitive English', () {
      expect(ids(query(text: 'TRACTOR')), ['m1', 'm5']);
    });

    test('Marathi', () {
      expect(ids(query(text: 'ट्रॅक्टर')), ['m1']);
      expect(ids(query(text: 'भाडे')), ['m1']);
    });

    test('extra spaces are ignored; every word must match', () {
      expect(ids(query(text: '  tractor    rental ')), ['m1']);
      expect(ids(query(text: 'rental')), ['m1', 'm2']);
    });

    test('matches description and provider name', () {
      expect(ids(query(text: 'combine')), ['m2']);
      expect(ids(query(text: 'GAMMA')), ['m3']);
    });

    test('words may match different fields', () {
      expect(ids(query(text: 'wheat beta')), ['m2']);
    });

    test('no match gives no results', () {
      expect(ids(query(text: 'drone')), isEmpty);
    });

    test('blank text matches everything', () {
      expect(query(text: '   ').searchTerms, isEmpty);
      expect(ids(query(text: '   ')), ['m1', 'm2', 'm3', 'm4', 'm5']);
    });

    test('zero-width joiners do not stop a match', () {
      expect(ids(query(text: 'ट्रॅ\u200Dक्टर')), ['m1']);
    });
  });

  group('location', () {
    test('a district includes listings serving places inside it', () {
      expect(ids(query(area: 'district-a')), ['m1', 'm2', 'm4', 'm5']);
    });

    test('a village includes listings serving its taluka or district', () {
      expect(ids(query(area: 'village-a1y')), ['m1', 'm2', 'm5']);
      expect(ids(query(area: 'village-a1x')), ['m1', 'm2', 'm4', 'm5']);
    });

    test('a sibling taluka or another district does not match', () {
      expect(ids(query(area: 'taluka-a2')), ['m1', 'm5']);
      expect(ids(query(area: 'district-b')), ['m3']);
    });

    test('an unknown area matches nothing', () {
      expect(ids(query(area: 'unknown')), isEmpty);
    });
  });

  group('price unit', () {
    test('only listings priced in the chosen unit', () {
      expect(ids(query(unit: PriceUnit.perHour)), ['m1', 'm3', 'm5']);
      expect(ids(query(unit: PriceUnit.perAcre)), ['m2']);
      expect(ids(query(unit: PriceUnit.perDay)), isEmpty);
    });

    test('"on request" is shown with any unit, hidden with a chosen unit', () {
      expect(ids(query()), contains('m4'));
      for (final unit in PriceUnit.values.where((u) => u.hasAmount)) {
        expect(ids(query(unit: unit)), isNot(contains('m4')), reason: '$unit');
      }
    });

    test('"on request" cannot be a price filter', () {
      expect(() => query(unit: PriceUnit.onRequest), throwsArgumentError);
    });

    test('results with a unit all share that unit', () {
      final result = query(unit: PriceUnit.perHour).apply(_all, areas);
      expect(result.map((l) => l.pricing.unit).toSet(), {PriceUnit.perHour});
    });
  });

  group('price range', () {
    test('needs a price unit', () {
      expect(
        () => query(range: PriceRange(maxRupees: 500)),
        throwsArgumentError,
      );
    });

    test('bounds are inclusive', () {
      expect(
        ids(query(unit: PriceUnit.perHour, range: PriceRange(minRupees: 800))),
        ['m1', 'm5'],
      );
      expect(
        ids(query(unit: PriceUnit.perHour, range: PriceRange(maxRupees: 500))),
        ['m3'],
      );
      expect(
        ids(
          query(
            unit: PriceUnit.perHour,
            range: PriceRange(minRupees: 500, maxRupees: 800),
          ),
        ),
        ['m1', 'm3', 'm5'],
      );
    });

    test('a range with no listings inside gives no results', () {
      expect(
        ids(
          query(
            unit: PriceUnit.perHour,
            range: PriceRange(minRupees: 501, maxRupees: 799),
          ),
        ),
        isEmpty,
      );
    });
  });

  group('PriceRange', () {
    test('needs at least one bound', () {
      expect(PriceRange.new, throwsArgumentError);
    });

    test('minimum cannot exceed maximum; equal is fine', () {
      expect(
        () => PriceRange(minRupees: 900, maxRupees: 800),
        throwsArgumentError,
      );
      expect(PriceRange(minRupees: 800, maxRupees: 800).contains(800), isTrue);
    });

    test('bounds must be between 0 and the 7-digit maximum', () {
      expect(() => PriceRange(minRupees: -1), throwsArgumentError);
      expect(
        () => PriceRange(maxRupees: maxPriceRupees + 1),
        throwsArgumentError,
      );
      expect(PriceRange(minRupees: 0).contains(1), isTrue);
    });

    test('contains', () {
      final range = PriceRange(minRupees: 10, maxRupees: 20);
      expect(range.contains(9), isFalse);
      expect(range.contains(10), isTrue);
      expect(range.contains(20), isTrue);
      expect(range.contains(21), isFalse);
      expect(PriceRange(maxRupees: 20).contains(1), isTrue);
      expect(PriceRange(minRupees: 10).contains(maxPriceRupees), isTrue);
    });
  });

  group('sorting', () {
    test('relevance keeps the catalogue order', () {
      expect(ids(query(area: 'district-a')), ['m1', 'm2', 'm4', 'm5']);
    });

    test('price sorting needs a price unit', () {
      expect(
        () => query(sort: ServiceSort.priceLowToHigh),
        throwsArgumentError,
      );
    });

    test('cheapest first within one unit; ties by title, then id', () {
      expect(
        ids(query(unit: PriceUnit.perHour, sort: ServiceSort.priceLowToHigh)),
        ['m3', 'm1', 'm5'],
      );
    });

    test('ties with the same title are ordered by id', () {
      final a = _listing(
        'tie-b',
        title: 'Same',
        area: 'district-a',
        pricing: _fixed(100, PriceUnit.perDay),
      );
      final b = _listing(
        'tie-a',
        title: 'Same',
        area: 'district-a',
        pricing: _fixed(100, PriceUnit.perDay),
      );
      final result = query(
        unit: PriceUnit.perDay,
        sort: ServiceSort.priceLowToHigh,
      ).apply([a, b], areas);
      expect(result.map((l) => l.id), ['tie-a', 'tie-b']);
    });
  });

  group('all filters together', () {
    test('text, area, unit and range combine', () {
      expect(
        ids(
          query(
            text: 'rental',
            area: 'district-a',
            unit: PriceUnit.perHour,
            range: PriceRange(maxRupees: 800),
          ),
        ),
        ['m1'],
      );
    });

    test('text in one district does not leak from another', () {
      expect(ids(query(text: 'tractor', area: 'district-b')), isEmpty);
    });
  });

  group('changing a query', () {
    final base = query(
      text: 'tractor',
      area: 'district-a',
      unit: PriceUnit.perHour,
      range: PriceRange(minRupees: 100),
      sort: ServiceSort.priceLowToHigh,
    );

    test('changing the unit clears the old range and keeps the sort', () {
      final changed = base.withPriceUnit(PriceUnit.perAcre);
      expect(changed.priceUnit, PriceUnit.perAcre);
      expect(changed.priceRange, isNull);
      expect(changed.sort, ServiceSort.priceLowToHigh);
      expect(changed.text, 'tractor');
      expect(changed.areaCode, 'district-a');
    });

    test('removing the unit also drops price sorting', () {
      final changed = base.withPriceUnit(null);
      expect(changed.priceUnit, isNull);
      expect(changed.priceRange, isNull);
      expect(changed.sort, ServiceSort.relevance);
    });

    test('text, area, range and sort can be changed', () {
      expect(base.withText('x').text, 'x');
      expect(base.withArea(null).areaCode, isNull);
      expect(base.withArea('district-b').areaCode, 'district-b');
      expect(base.withPriceRange(null).priceRange, isNull);
      expect(base.withSort(ServiceSort.relevance).sort, ServiceSort.relevance);
    });

    test('clearing filters keeps category and text, sets the area', () {
      final cleared = base.clearedFilters(areaCode: 'district-b');
      expect(cleared.category, ServiceCategory.machineryRental);
      expect(cleared.text, 'tractor');
      expect(cleared.areaCode, 'district-b');
      expect(cleared.priceUnit, isNull);
      expect(cleared.priceRange, isNull);
      expect(cleared.sort, ServiceSort.relevance);
      expect(base.clearedFilters().areaCode, isNull);
    });

    test('value equality', () {
      expect(base.withText('tractor'), base);
      expect(base.withText('other'), isNot(base));
    });
  });

  test('rejects a malformed area code', () {
    expect(() => query(area: 'Pune'), throwsArgumentError);
  });

  test('results cannot be modified', () {
    expect(() => query().apply(_all, areas).clear(), throwsUnsupportedError);
  });
}

import 'dart:io';

import 'package:agriconnect/features/discovery/application/discovery_providers.dart';
import 'package:agriconnect/features/discovery/data/demo_service_catalog_repository.dart';
import 'package:agriconnect/features/discovery/data/unavailable_service_catalog_repository.dart';
import 'package:agriconnect/features/discovery/domain/pricing.dart';
import 'package:agriconnect/features/discovery/domain/service_category.dart';
import 'package:agriconnect/features/discovery/domain/service_listing.dart';
import 'package:agriconnect/features/location/data/bundled_location_repository.dart';
import 'package:agriconnect/features/location/domain/admin_area.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../tool/check_demo_excluded.dart' as release_check;

void main() {
  final demo = DemoServiceCatalogRepository();
  final listings = demo.allListings;

  group('demo listings are honest', () {
    test('about nine listings, three per category', () {
      expect(listings, hasLength(9));
      for (final category in ServiceCategory.values) {
        expect(
          listings.where((l) => l.category == category),
          hasLength(3),
          reason: category.name,
        );
      }
    });

    test('every listing is marked demo, not verified, illustrative price', () {
      for (final listing in listings) {
        expect(listing.isDemo, isTrue, reason: listing.id);
        expect(
          listing.verification,
          VerificationStatus.notVerified,
          reason: listing.id,
        );
        expect(listing.pricing.isIllustrative, isTrue, reason: listing.id);
      }
      expect(demo.isDemo, isTrue);
    });

    test('titles say "Demo" and providers say "Sample provider" in both '
        'languages', () {
      for (final listing in listings) {
        expect(listing.title.en, startsWith('Demo '), reason: listing.id);
        expect(listing.title.mr, startsWith('डेमो '), reason: listing.id);
        expect(listing.id, startsWith('demo-'));
        expect(listing.provider.displayName.en, startsWith('Sample provider '));
        expect(
          listing.provider.displayName.mr,
          startsWith('नमुना सेवा पुरवठादार '),
        );
      }
    });

    test('descriptions say the listing is not real, in both languages', () {
      for (final listing in listings) {
        expect(
          listing.description.en,
          contains('This is not a real service, provider or price.'),
        );
        expect(
          listing.description.mr,
          contains('ही खरी सेवा, पुरवठादार किंवा किंमत नाही.'),
        );
      }
    });

    test('any supplied availability is marked as sample text', () {
      final withAvailability = listings.where((l) => l.availability != null);
      expect(withAvailability, isNotEmpty, reason: 'one shows the layout');
      for (final listing in withAvailability) {
        expect(listing.availability!.en, startsWith('Sample text only'));
        expect(listing.availability!.mr, startsWith('फक्त नमुना मजकूर'));
      }
    });

    test('no contact details, ratings or verification claims', () {
      final phone = RegExp(r'\d{6,}');
      final banned = RegExp(
        r'verified|certified|rating|review|stars?\b|\+91|@|www\.|http',
        caseSensitive: false,
      );
      for (final listing in listings) {
        final texts = [
          ...listing.title.all,
          ...listing.description.all,
          ...listing.provider.displayName.all,
          ...?listing.availability?.all,
        ];
        for (final text in texts) {
          expect(text, isNot(matches(phone)), reason: text);
          expect(text, isNot(contains(banned)), reason: text);
        }
      }
    });

    test('ids are unique', () {
      expect(listings.map((l) => l.id).toSet(), hasLength(listings.length));
    });

    test('serves only whole pilot districts from the place data', () {
      final areas = parseLocationData(
        File(BundledLocationRepository.assetPath).readAsStringSync(),
      );
      for (final listing in listings) {
        for (final code in listing.areasServed) {
          expect(
            areas.area(code)?.level,
            AreaLevel.district,
            reason: '${listing.id}: $code',
          );
        }
      }
    });

    test('mixes price units, including "on request"', () {
      final units = listings.map((l) => l.pricing.unit).toSet();
      expect(units, containsAll([PriceUnit.onRequest, PriceUnit.perAcre]));
    });
  });

  group('DemoServiceCatalogRepository', () {
    test('lists one category in catalogue order', () async {
      final drones = await demo.listings(ServiceCategory.droneSpraying);
      expect(drones.map((l) => l.id), [
        'demo-drone-spraying-1',
        'demo-drone-spraying-2',
        'demo-drone-spraying-3',
      ]);
    });

    test('finds a listing by id; unknown ids give null', () async {
      expect(
        (await demo.listing('demo-crop-advice-2'))?.id,
        'demo-crop-advice-2',
      );
      expect(await demo.listing('nothing'), isNull);
    });
  });

  group('UnavailableServiceCatalogRepository', () {
    const unavailable = UnavailableServiceCatalogRepository();

    test('has no listings and is not a demo', () async {
      expect(unavailable.isDemo, isFalse);
      for (final category in ServiceCategory.values) {
        expect(await unavailable.listings(category), isEmpty);
      }
      expect(await unavailable.listing('demo-tractor-rental-1'), isNull);
    });
  });

  group('catalogue selection', () {
    ProviderContainer container({bool? demoEnabled}) {
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          if (demoEnabled != null)
            demoCatalogEnabledProvider.overrideWithValue(demoEnabled),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('this test build did not ask for the demo: unavailable catalogue', () {
      final c = container();
      expect(c.read(demoCatalogEnabledProvider), isFalse);
      expect(
        c.read(serviceCatalogRepositoryProvider),
        isA<UnavailableServiceCatalogRepository>(),
      );
    });

    test('demo allowed: demo catalogue', () {
      expect(
        container(demoEnabled: true).read(serviceCatalogRepositoryProvider),
        isA<DemoServiceCatalogRepository>(),
      );
    });

    test('demo not allowed: unavailable catalogue', () {
      expect(
        container(demoEnabled: false).read(serviceCatalogRepositoryProvider),
        isA<UnavailableServiceCatalogRepository>(),
      );
    });
  });

  group('release check script', () {
    final demoSource = File(
      'lib/features/discovery/data/demo_service_catalog_repository.dart',
    ).readAsStringSync();

    test('looks for texts that really are in the demo data', () {
      final texts = [
        for (final l in listings) ...[
          l.id,
          ...l.title.all,
          ...l.provider.displayName.all,
          ...?l.availability?.all,
        ],
      ].join('\n');
      for (final marker in release_check.demoMarkers) {
        expect(texts, contains(marker), reason: marker);
      }
    });

    test('its markers appear only in the demo catalogue source', () {
      for (final marker in release_check.demoMarkers) {
        expect(
          demoSource.contains(marker) ||
              demoSource.contains("'${marker.trim()}"),
          isTrue,
          reason: marker,
        );
      }
      final libFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart') || f.path.endsWith('.arb'))
          .where((f) => !f.path.contains('demo_service_catalog_repository'));
      for (final file in libFiles) {
        final text = file.readAsStringSync();
        for (final marker in release_check.demoMarkers) {
          expect(text, isNot(contains(marker)), reason: file.path);
        }
      }
    });
  });
}

import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/location/domain/selected_location.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/location_fixture.dart';

void main() {
  final areas = testHierarchy();

  group('SelectedLocation', () {
    test('a district alone is enough', () {
      final location = SelectedLocation(districtCode: 'district-a');
      expect(location.talukaCode, isNull);
      expect(location.villageCode, isNull);
      expect(location.mostSpecificCode, 'district-a');
    });

    test('every Phase 1 district code can be selected', () {
      for (final district in District.values) {
        expect(
          SelectedLocation(districtCode: district.code).districtCode,
          district.code,
        );
      }
    });

    test('most specific code', () {
      expect(
        SelectedLocation(
          districtCode: 'district-a',
          talukaCode: 'taluka-a1',
        ).mostSpecificCode,
        'taluka-a1',
      );
      expect(
        SelectedLocation(
          districtCode: 'district-a',
          talukaCode: 'taluka-a1',
          villageCode: 'village-a1x',
        ).mostSpecificCode,
        'village-a1x',
      );
    });

    test('a village needs its taluka', () {
      expect(
        () => SelectedLocation(
          districtCode: 'district-a',
          villageCode: 'village-a1x',
        ),
        throwsArgumentError,
      );
    });

    test('rejects malformed codes', () {
      expect(() => SelectedLocation(districtCode: ''), throwsArgumentError);
      expect(() => SelectedLocation(districtCode: 'Pune'), throwsArgumentError);
      expect(
        () => SelectedLocation(districtCode: 'pune', talukaCode: 'a b'),
        throwsArgumentError,
      );
    });

    test('value equality', () {
      expect(
        SelectedLocation(districtCode: 'pune'),
        SelectedLocation(districtCode: 'pune'),
      );
      expect(
        SelectedLocation(districtCode: 'pune'),
        isNot(SelectedLocation(districtCode: 'satara')),
      );
    });

    group('isConsistentWith', () {
      test('accepts places that exist and fit together', () {
        expect(
          SelectedLocation(districtCode: 'district-a').isConsistentWith(areas),
          isTrue,
        );
        expect(
          SelectedLocation(
            districtCode: 'district-a',
            talukaCode: 'taluka-a1',
            villageCode: 'village-a1y',
          ).isConsistentWith(areas),
          isTrue,
        );
      });

      test('rejects an unknown district (for example after a data update)', () {
        expect(
          SelectedLocation(districtCode: 'gone').isConsistentWith(areas),
          isFalse,
        );
      });

      test('rejects a code of the wrong level', () {
        expect(
          SelectedLocation(districtCode: 'taluka-a1').isConsistentWith(areas),
          isFalse,
        );
        expect(
          SelectedLocation(
            districtCode: 'district-a',
            talukaCode: 'village-a1x',
          ).isConsistentWith(areas),
          isFalse,
        );
      });

      test('rejects a taluka from another district', () {
        expect(
          SelectedLocation(
            districtCode: 'district-b',
            talukaCode: 'taluka-a1',
          ).isConsistentWith(areas),
          isFalse,
        );
      });

      test('rejects a village from another taluka', () {
        expect(
          SelectedLocation(
            districtCode: 'district-a',
            talukaCode: 'taluka-a2',
            villageCode: 'village-a1x',
          ).isConsistentWith(areas),
          isFalse,
        );
      });

      test('rejects an unknown taluka or village', () {
        expect(
          SelectedLocation(
            districtCode: 'district-a',
            talukaCode: 'unknown',
          ).isConsistentWith(areas),
          isFalse,
        );
        expect(
          SelectedLocation(
            districtCode: 'district-a',
            talukaCode: 'taluka-a1',
            villageCode: 'unknown',
          ).isConsistentWith(areas),
          isFalse,
        );
      });
    });
  });
}

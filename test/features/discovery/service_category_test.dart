import 'package:agriconnect/features/discovery/domain/service_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ServiceCategory', () {
    test('exactly the three MVP categories', () {
      expect(ServiceCategory.values, [
        ServiceCategory.machineryRental,
        ServiceCategory.consultants,
        ServiceCategory.droneSpraying,
      ]);
    });

    test('route slugs are stable and unique', () {
      expect(ServiceCategory.values.map((c) => c.slug), [
        'machinery-rental',
        'consultants',
        'drone-spraying',
      ]);
    });

    test('fromSlug round-trips and ignores unknown values', () {
      for (final category in ServiceCategory.values) {
        expect(ServiceCategory.fromSlug(category.slug), category);
      }
      expect(ServiceCategory.fromSlug('machineryRental'), isNull);
      expect(ServiceCategory.fromSlug('Consultants'), isNull);
      expect(ServiceCategory.fromSlug(''), isNull);
      expect(ServiceCategory.fromSlug(null), isNull);
    });
  });
}

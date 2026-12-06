import '../../../location/domain/admin_area.dart';
import '../../domain/service_listing.dart';

/// Names of the places [listing] serves, in [languageCode], in the listing's
/// order. Codes missing from the place data are left out rather than shown
/// as codes.
List<String> servedAreaNames(
  ServiceListing listing,
  AreaHierarchy areas,
  String languageCode,
) {
  final names = <String>[];
  for (final code in listing.areasServed) {
    final area = areas.area(code);
    if (area != null) names.add(area.name.resolve(languageCode));
  }
  return names;
}

import 'service_category.dart';
import 'service_listing.dart';

/// Source of service listings.
///
/// Search, filtering and sorting are done by `ServiceQuery`, so the same
/// rules apply whatever the source.
abstract interface class ServiceCatalogRepository {
  /// Whether this catalogue holds demo data only. The screens show a notice
  /// whenever it does.
  bool get isDemo;

  /// The listings of [category], in the catalogue's own order.
  Future<List<ServiceListing>> listings(ServiceCategory category);

  /// The listing with [id], or null if it does not exist (any more).
  Future<ServiceListing?> listing(String id);
}

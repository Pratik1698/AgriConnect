import '../domain/service_catalog_repository.dart';
import '../domain/service_category.dart';
import '../domain/service_listing.dart';

/// The catalogue used until real listings exist: it holds no listings, so
/// the screens honestly say that no services are listed yet.
///
/// Used by every release build and by debug builds without the demo flag.
class UnavailableServiceCatalogRepository implements ServiceCatalogRepository {
  const UnavailableServiceCatalogRepository();

  @override
  bool get isDemo => false;

  @override
  Future<List<ServiceListing>> listings(ServiceCategory category) async =>
      const [];

  @override
  Future<ServiceListing?> listing(String id) async => null;
}

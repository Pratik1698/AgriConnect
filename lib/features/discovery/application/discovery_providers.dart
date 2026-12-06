import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_config.dart';
import '../../location/application/location_providers.dart';
import '../data/demo_service_catalog_repository.dart';
import '../data/unavailable_service_catalog_repository.dart';
import '../domain/pricing.dart';
import '../domain/service_catalog_repository.dart';
import '../domain/service_category.dart';
import '../domain/service_listing.dart';
import '../domain/service_query.dart';

/// Whether this build may show the demo catalogue (see
/// [demoCatalogAllowed]). Tests override it.
final demoCatalogEnabledProvider = Provider<bool>(
  (ref) => demoCatalogAllowed(
    requested: AppConfig.demoCatalogRequested,
    isDebug: kDebugMode,
    environment: AppConfig.environment,
  ),
);

/// The service catalogue.
///
/// Phase 2 has no real listings: the demo catalogue in explicitly enabled
/// debug builds, otherwise the empty "unavailable" catalogue.
///
/// `kDebugMode` is a compile-time constant, so in release builds the demo
/// branch is removed entirely, and the demo data is not part of the app.
final serviceCatalogRepositoryProvider = Provider<ServiceCatalogRepository>((
  ref,
) {
  if (kDebugMode && ref.watch(demoCatalogEnabledProvider)) {
    return DemoServiceCatalogRepository();
  }
  return const UnavailableServiceCatalogRepository();
});

/// Every listing of a category, unfiltered.
final categoryListingsProvider =
    FutureProvider.family<List<ServiceListing>, ServiceCategory>(
      (ref, category) =>
          ref.watch(serviceCatalogRepositoryProvider).listings(category),
    );

/// One listing by id; null if it does not exist (any more).
final serviceListingProvider = FutureProvider.family<ServiceListing?, String>(
  (ref, id) => ref.watch(serviceCatalogRepositoryProvider).listing(id),
);

/// The code of the farmer's chosen place, or null.
final selectedAreaCodeProvider = Provider<String?>(
  (ref) => ref.watch(
    selectedLocationProvider.select((v) => v.value?.mostSpecificCode),
  ),
);

/// The search and filters of one category.
///
/// Kept for the whole app session (also through login), so returning to a
/// list shows the same search and filters. Starts limited to the chosen
/// location; choosing another location starts a fresh search there.
class ServiceQueryController extends Notifier<ServiceQuery> {
  ServiceQueryController(this.category);

  final ServiceCategory category;

  @override
  ServiceQuery build() => ServiceQuery(
    category: category,
    areaCode: ref.watch(selectedAreaCodeProvider),
  );

  void setText(String text) {
    if (text != state.text) state = state.withText(text);
  }

  /// Applies the filter sheet's choices together.
  void applyFilters({
    required String? areaCode,
    required PriceUnit? priceUnit,
    required PriceRange? priceRange,
    required ServiceSort sort,
  }) {
    state = ServiceQuery(
      category: category,
      text: state.text,
      areaCode: areaCode,
      priceUnit: priceUnit,
      priceRange: priceUnit == null ? null : priceRange,
      sort: priceUnit == null ? ServiceSort.relevance : sort,
    );
  }

  /// Resets every filter; the category and search text stay, and the area
  /// returns to the chosen location.
  void clearFilters() => state = state.clearedFilters(
    areaCode: ref.read(selectedAreaCodeProvider),
  );
}

final serviceQueryProvider =
    NotifierProvider.family<
      ServiceQueryController,
      ServiceQuery,
      ServiceCategory
    >(ServiceQueryController.new);

/// How many filters differ from the defaults (shown on the Filters button).
int activeFilterCount(ServiceQuery query, String? chosenAreaCode) =>
    (query.areaCode != chosenAreaCode ? 1 : 0) +
    (query.priceUnit != null ? 1 : 0) +
    (query.priceRange != null ? 1 : 0) +
    (query.sort != ServiceSort.relevance ? 1 : 0);

/// The listings of a category that match its current search and filters.
///
/// A plain (synchronous) provider: typing in the search box updates the
/// results at once, without a loading flash.
final serviceResultsProvider =
    Provider.family<AsyncValue<List<ServiceListing>>, ServiceCategory>((
      ref,
      category,
    ) {
      final listings = ref.watch(categoryListingsProvider(category));
      final areas = ref.watch(areaHierarchyProvider);
      final query = ref.watch(serviceQueryProvider(category));
      for (final value in [listings, areas]) {
        if (value case AsyncError(:final error, :final stackTrace)) {
          return AsyncError(error, stackTrace);
        }
      }
      if (listings case AsyncData(value: final list)) {
        if (areas case AsyncData(value: final hierarchy)) {
          return AsyncData(query.apply(list, hierarchy));
        }
      }
      return const AsyncLoading();
    });

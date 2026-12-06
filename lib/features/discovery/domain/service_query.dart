import 'package:flutter/foundation.dart';

import '../../location/domain/admin_area.dart';
import 'pricing.dart';
import 'service_category.dart';
import 'service_listing.dart';

/// How results are ordered.
enum ServiceSort {
  /// The catalogue's own order.
  relevance,

  /// Cheapest first. Only possible within one price unit.
  priceLowToHigh,
}

/// An inclusive price range in whole rupees. Either bound may be open, but
/// not both.
@immutable
final class PriceRange {
  /// Throws [ArgumentError] if both bounds are missing, a bound is outside
  /// 0 to [maxPriceRupees], or [minRupees] is above [maxRupees].
  PriceRange({this.minRupees, this.maxRupees}) {
    final min = minRupees;
    final max = maxRupees;
    if (min == null && max == null) {
      throw ArgumentError('A price range needs at least one bound');
    }
    if (min != null) RangeError.checkValueInInterval(min, 0, maxPriceRupees);
    if (max != null) RangeError.checkValueInInterval(max, 0, maxPriceRupees);
    if (min != null && max != null && min > max) {
      throw ArgumentError.value(min, 'minRupees', 'Above the maximum');
    }
  }

  final int? minRupees;
  final int? maxRupees;

  /// Whether [rupees] lies in the range, bounds included.
  bool contains(int rupees) =>
      (minRupees == null || rupees >= minRupees!) &&
      (maxRupees == null || rupees <= maxRupees!);

  @override
  bool operator ==(Object other) =>
      other is PriceRange &&
      other.minRupees == minRupees &&
      other.maxRupees == maxRupees;

  @override
  int get hashCode => Object.hash(minRupees, maxRupees);
}

/// Normalizes text for searching: lowercase, without zero-width joiners
/// (which Marathi keyboards insert inconsistently), with runs of whitespace
/// turned into single spaces and the ends trimmed.
String normalizeSearchText(String text) => text
    .replaceAll(RegExp('[\u200C\u200D]'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .toLowerCase();

/// A search within one category, with optional filters.
///
/// All active parts apply together. Price filtering and price sorting need a
/// [priceUnit], so prices in different units are never compared, and
/// listings priced "on request" never match a price filter.
@immutable
final class ServiceQuery {
  /// Throws [ArgumentError] if:
  /// - [areaCode] is malformed;
  /// - [priceUnit] is [PriceUnit.onRequest] (it has no prices to filter);
  /// - [priceRange] or price sorting is used without a [priceUnit].
  ServiceQuery({
    required this.category,
    this.text = '',
    this.areaCode,
    this.priceUnit,
    this.priceRange,
    this.sort = ServiceSort.relevance,
  }) : searchTerms = List.unmodifiable(
         normalizeSearchText(text).split(' ').where((t) => t.isNotEmpty),
       ) {
    final area = areaCode;
    if (area != null && !isValidAreaCode(area)) {
      throw ArgumentError.value(area, 'areaCode', 'Malformed area code');
    }
    final unit = priceUnit;
    if (unit != null && !unit.hasAmount) {
      throw ArgumentError.value(unit, 'priceUnit', 'Has no prices to filter');
    }
    if (unit == null && priceRange != null) {
      throw ArgumentError.value(
        priceRange,
        'priceRange',
        'A price range needs a price unit',
      );
    }
    if (unit == null && sort == ServiceSort.priceLowToHigh) {
      throw ArgumentError.value(sort, 'sort', 'Price sorting needs a unit');
    }
  }

  final ServiceCategory category;

  /// The search text as typed.
  final String text;

  /// The normalized words of [text]. A listing matches when every word
  /// appears in its title, description or provider name, in English or
  /// Marathi.
  final List<String> searchTerms;

  /// Only places that overlap this area (any level), or null for anywhere.
  final String? areaCode;

  /// Only listings priced in this unit, or null for any unit.
  final PriceUnit? priceUnit;

  /// Only listings priced within this range (needs [priceUnit]).
  final PriceRange? priceRange;

  final ServiceSort sort;

  /// The same query with new search text.
  ServiceQuery withText(String text) => _copy(text: text);

  /// The same query limited to [areaCode], or anywhere if null.
  ServiceQuery withArea(String? areaCode) => _copy(areaCode: () => areaCode);

  /// The same query with a new price unit. The price range is cleared
  /// (it belonged to the old unit), and price sorting is dropped when the
  /// unit is removed.
  ServiceQuery withPriceUnit(PriceUnit? unit) => _copy(
    priceUnit: () => unit,
    priceRange: () => null,
    sort: unit == null ? ServiceSort.relevance : sort,
  );

  /// The same query with a new price range (needs a price unit).
  ServiceQuery withPriceRange(PriceRange? range) =>
      _copy(priceRange: () => range);

  /// The same query with a new order (price sorting needs a price unit).
  ServiceQuery withSort(ServiceSort sort) => _copy(sort: sort);

  /// The query with every filter reset: the category and search text stay,
  /// and the area becomes [areaCode] (normally the saved location).
  ServiceQuery clearedFilters({String? areaCode}) =>
      ServiceQuery(category: category, text: text, areaCode: areaCode);

  ServiceQuery _copy({
    String? text,
    String? Function()? areaCode,
    PriceUnit? Function()? priceUnit,
    PriceRange? Function()? priceRange,
    ServiceSort? sort,
  }) => ServiceQuery(
    category: category,
    text: text ?? this.text,
    areaCode: areaCode == null ? this.areaCode : areaCode(),
    priceUnit: priceUnit == null ? this.priceUnit : priceUnit(),
    priceRange: priceRange == null ? this.priceRange : priceRange(),
    sort: sort ?? this.sort,
  );

  /// Whether [listing] satisfies every part of this query. [areas] is used
  /// to decide whether places overlap.
  bool matches(ServiceListing listing, AreaHierarchy areas) =>
      listing.category == category &&
      _matchesArea(listing, areas) &&
      _matchesPrice(listing) &&
      _matchesText(listing);

  /// The listings matching this query, in the requested order.
  ///
  /// [ServiceSort.relevance] keeps the input order. Price sorting orders by
  /// amount, then English title, then id, so the result is always the same.
  List<ServiceListing> apply(
    Iterable<ServiceListing> listings,
    AreaHierarchy areas,
  ) {
    final result = listings.where((l) => matches(l, areas)).toList();
    if (sort == ServiceSort.priceLowToHigh) {
      // Every result has an amount: the price unit filter removed the rest.
      result.sort((a, b) {
        final byPrice = a.pricing.amountRupees!.compareTo(
          b.pricing.amountRupees!,
        );
        if (byPrice != 0) return byPrice;
        final byTitle = a.title.en.compareTo(b.title.en);
        return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
      });
    }
    return List.unmodifiable(result);
  }

  bool _matchesArea(ServiceListing listing, AreaHierarchy areas) {
    final area = areaCode;
    if (area == null) return true;
    return listing.areasServed.any((served) => areas.overlaps(served, area));
  }

  bool _matchesPrice(ServiceListing listing) {
    final unit = priceUnit;
    if (unit == null) return true;
    final pricing = listing.pricing;
    if (pricing.unit != unit) return false;
    final range = priceRange;
    return range == null || range.contains(pricing.amountRupees!);
  }

  bool _matchesText(ServiceListing listing) {
    if (searchTerms.isEmpty) return true;
    final fields = [
      ...listing.title.all,
      ...listing.description.all,
      ...listing.provider.displayName.all,
    ].map(normalizeSearchText).toList();
    return searchTerms.every(
      (term) => fields.any((field) => field.contains(term)),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ServiceQuery &&
      other.category == category &&
      other.text == text &&
      other.areaCode == areaCode &&
      other.priceUnit == priceUnit &&
      other.priceRange == priceRange &&
      other.sort == sort;

  @override
  int get hashCode =>
      Object.hash(category, text, areaCode, priceUnit, priceRange, sort);
}

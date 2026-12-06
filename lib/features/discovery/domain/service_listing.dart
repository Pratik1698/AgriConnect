import 'package:flutter/foundation.dart';

import '../../../core/text/localized_text.dart';
import '../../location/domain/admin_area.dart';
import 'pricing.dart';
import 'service_category.dart';

/// Whether a listing's provider has been verified.
///
/// Only [notVerified] exists: there is no verification process yet, so the
/// app cannot claim that any provider is verified. A verified value may be
/// added only together with an approved verification process.
enum VerificationStatus { notVerified }

/// Longest allowed listing or provider id, in characters.
const int maxListingIdLength = 64;

final RegExp _idPattern = RegExp(r'^[a-z0-9][a-z0-9_-]*$');

/// Whether [id] is a well-formed listing or provider id: lowercase letters,
/// digits, `_` and `-`, starting with a letter or digit.
bool isValidListingId(String id) =>
    id.length <= maxListingIdLength && _idPattern.hasMatch(id);

/// The public part of a provider shown with a listing.
///
/// Deliberately limited to an id and a display name: no phone number,
/// email, address or other private details.
@immutable
final class ProviderSummary {
  /// Throws [ArgumentError] if [id] is malformed.
  ProviderSummary({required this.id, required this.displayName}) {
    if (!isValidListingId(id)) {
      throw ArgumentError.value(id, 'id', 'Malformed provider id');
    }
  }

  final String id;
  final LocalizedText displayName;

  @override
  bool operator ==(Object other) =>
      other is ProviderSummary &&
      other.id == id &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(id, displayName);
}

/// A service offered by a provider.
@immutable
final class ServiceListing {
  /// Throws [ArgumentError] if:
  /// - the id or an area code is malformed;
  /// - no area is served;
  /// - [isDemo] is true but the price is not marked illustrative (a demo
  ///   listing must never show a price as if it were real).
  ServiceListing({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.provider,
    required Iterable<String> areasServed,
    required this.pricing,
    required this.isDemo,
    this.availability,
    this.verification = VerificationStatus.notVerified,
  }) : areasServed = Set.unmodifiable(areasServed) {
    if (!isValidListingId(id)) {
      throw ArgumentError.value(id, 'id', 'Malformed listing id');
    }
    if (this.areasServed.isEmpty) {
      throw ArgumentError.value(
        areasServed,
        'areasServed',
        'At least one area is required',
      );
    }
    for (final code in this.areasServed) {
      if (!isValidAreaCode(code)) {
        throw ArgumentError.value(code, 'areasServed', 'Malformed area code');
      }
    }
    if (isDemo && !pricing.isIllustrative) {
      throw ArgumentError.value(
        pricing,
        'pricing',
        'A demo listing must have an illustrative price',
      );
    }
  }

  final String id;
  final ServiceCategory category;
  final LocalizedText title;
  final LocalizedText description;
  final ProviderSummary provider;

  /// Codes of the places served (any level). Serving a district covers
  /// every taluka and village in it.
  final Set<String> areasServed;

  final Pricing pricing;

  /// When the service is available, or null when not supplied. Never
  /// filled in with a guess.
  final LocalizedText? availability;

  final VerificationStatus verification;

  /// Whether this is sample data for demonstration, not a real service.
  /// Always shown to the farmer when true.
  final bool isDemo;

  @override
  bool operator ==(Object other) =>
      other is ServiceListing &&
      other.id == id &&
      other.category == category &&
      other.title == title &&
      other.description == description &&
      other.provider == provider &&
      setEquals(other.areasServed, areasServed) &&
      other.pricing == pricing &&
      other.availability == availability &&
      other.verification == verification &&
      other.isDemo == isDemo;

  @override
  int get hashCode => Object.hash(
    id,
    category,
    title,
    description,
    provider,
    Object.hashAllUnordered(areasServed),
    pricing,
    availability,
    verification,
    isDemo,
  );

  @override
  String toString() => 'ServiceListing($id)';
}

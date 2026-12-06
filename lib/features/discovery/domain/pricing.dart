import 'package:flutter/foundation.dart';

/// What a price is charged for. Prices in different units cannot be
/// compared with each other.
enum PriceUnit {
  perHour,
  perAcre,
  perDay,
  perVisit,

  /// No fixed price: agreed with the provider. Has no amount.
  onRequest;

  /// Whether prices in this unit have an amount.
  bool get hasAmount => this != PriceUnit.onRequest;
}

/// Highest accepted price, in whole rupees (7 digits).
const int maxPriceRupees = 9999999;

/// The price of a service.
///
/// A price "on request" has no amount at all; it is never treated as ₹0.
@immutable
final class Pricing {
  /// A fixed price of [rupees] per [unit].
  ///
  /// Throws [ArgumentError] if [unit] is [PriceUnit.onRequest] or [rupees]
  /// is not between 1 and [maxPriceRupees].
  Pricing.fixed({
    required int rupees,
    required this.unit,
    required this.isIllustrative,
  }) : amountRupees = rupees {
    if (!unit.hasAmount) {
      throw ArgumentError.value(unit, 'unit', 'Use Pricing.onRequest');
    }
    if (rupees < 1 || rupees > maxPriceRupees) {
      throw RangeError.range(rupees, 1, maxPriceRupees, 'rupees');
    }
  }

  /// A price agreed with the provider, with no amount.
  const Pricing.onRequest({required this.isIllustrative})
    : amountRupees = null,
      unit = PriceUnit.onRequest;

  /// The amount in whole rupees; null exactly when [unit] is
  /// [PriceUnit.onRequest].
  final int? amountRupees;

  final PriceUnit unit;

  /// Whether this is a sample price for demonstration, not a real or
  /// confirmed market price.
  final bool isIllustrative;

  @override
  bool operator ==(Object other) =>
      other is Pricing &&
      other.amountRupees == amountRupees &&
      other.unit == unit &&
      other.isIllustrative == isIllustrative;

  @override
  int get hashCode => Object.hash(amountRupees, unit, isIllustrative);

  @override
  String toString() =>
      'Pricing(${amountRupees ?? '-'} ${unit.name}'
      '${isIllustrative ? ', illustrative' : ''})';
}

import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/pricing.dart';

/// The price as text, for example "₹800 per hour" (Western digits).
/// A price on request has no amount and is never shown as ₹0.
String priceLabel(AppLocalizations l10n, Pricing pricing) {
  final amount = pricing.amountRupees;
  if (amount == null) return l10n.priceOnRequest;
  final rupees = formatRupees(amount);
  return switch (pricing.unit) {
    PriceUnit.perHour => l10n.pricePerHour(rupees),
    PriceUnit.perAcre => l10n.pricePerAcre(rupees),
    PriceUnit.perDay => l10n.pricePerDay(rupees),
    PriceUnit.perVisit => l10n.pricePerVisit(rupees),
    PriceUnit.onRequest => l10n.priceOnRequest,
  };
}

/// Name of a price unit, for the filters.
String priceUnitName(AppLocalizations l10n, PriceUnit unit) => switch (unit) {
  PriceUnit.perHour => l10n.unitPerHour,
  PriceUnit.perAcre => l10n.unitPerAcre,
  PriceUnit.perDay => l10n.unitPerDay,
  PriceUnit.perVisit => l10n.unitPerVisit,
  PriceUnit.onRequest => l10n.priceOnRequest,
};

/// Shows a price, and under it "Sample price – not a market rate" when the
/// price is illustrative.
class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.pricing, this.style});

  final Pricing pricing;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          priceLabel(l10n, pricing),
          style: style ?? theme.textTheme.titleMedium,
        ),
        if (pricing.isIllustrative)
          Text(
            l10n.priceIllustrative,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/service_listing.dart';
import 'demo_badge.dart';
import 'price_text.dart';

/// One listing in a service list. Every card shows the same information in
/// the same order, so listings can be compared: title, provider, areas
/// served, price, and availability when supplied.
class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.listing,
    required this.areaNames,
    required this.onTap,
  });

  final ServiceListing listing;
  final List<String> areaNames;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final availability = listing.availability;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (listing.isDemo) ...[
                const DemoBadge(),
                const SizedBox(height: 8),
              ],
              Text(
                listing.title.resolve(language),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.person_outline_rounded,
                text: listing.provider.displayName.resolve(language),
              ),
              if (areaNames.isNotEmpty)
                _InfoRow(
                  icon: Icons.place_outlined,
                  text: l10n.listingServes(areaNames.join(', ')),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.currency_rupee_rounded,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: PriceText(pricing: listing.pricing)),
                  ],
                ),
              ),
              if (availability != null)
                _InfoRow(
                  icon: Icons.schedule_rounded,
                  text: availability.resolve(language),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

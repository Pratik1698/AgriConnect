import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../location/presentation/location_chip.dart';
import '../../location/presentation/profile_location_suggestion.dart';
import '../domain/service_category.dart';
import 'category_card.dart';

/// The farmer home content: location, profile suggestion and the three
/// service categories. Used by the public farmer home (`/browse`) and by the
/// signed-in home screen in farmer mode.
///
/// Not scrollable itself: the screen that shows it scrolls.
class FarmerHomeView extends StatelessWidget {
  const FarmerHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.appTagline,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        const LocationChip(),
        const ProfileLocationSuggestion(),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            l10n.browseServicesHeading,
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        for (final category in ServiceCategory.values)
          CategoryCard(
            category: category,
            onTap: () => context.push(AppRoutes.category(category)),
          ),
      ],
    );
  }
}

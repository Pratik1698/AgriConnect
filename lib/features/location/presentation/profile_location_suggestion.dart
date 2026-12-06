import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../application/location_providers.dart';

/// Offers the district from the signed-in user's profile while no location
/// is chosen. Nothing is saved until the farmer taps "Use ...".
class ProfileLocationSuggestion extends ConsumerWidget {
  const ProfileLocationSuggestion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestion = ref.watch(profileLocationSuggestionProvider);
    final areas = ref.watch(areaHierarchyProvider).value;
    if (suggestion == null || areas == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final name = areas.area(suggestion.districtCode)!.name.resolve(language);

    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.locationSuggestionTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await ref
                        .read(selectedLocationProvider.notifier)
                        .select(suggestion);
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l10n.locationSaved(name))),
                      );
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.locationSuggestionUse(name)),
                ),
                OutlinedButton(
                  onPressed: () => context.push(AppRoutes.browseLocation),
                  child: Text(l10n.locationSuggestionOther),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

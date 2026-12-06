import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../application/location_providers.dart';

/// The chosen district (or "Choose location"), with a Change action that
/// opens the location picker.
class LocationChip extends ConsumerWidget {
  const LocationChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final code = ref.watch(
      selectedLocationProvider.select((v) => v.value?.mostSpecificCode),
    );
    final areas = ref.watch(areaHierarchyProvider).value;
    final name = code == null
        ? null
        : areas?.area(code)?.name.resolve(language);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.browseLocation),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.place_rounded,
                size: 32,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: name == null
                    ? Text(
                        l10n.locationChoose,
                        style: theme.textTheme.titleLarge,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.locationYourDistrict,
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(name, style: theme.textTheme.titleLarge),
                        ],
                      ),
              ),
              if (name != null) ...[
                const SizedBox(width: 8),
                Text(
                  l10n.locationChange,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

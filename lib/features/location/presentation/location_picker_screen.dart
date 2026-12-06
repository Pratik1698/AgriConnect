import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../l10n/app_localizations.dart';
import '../application/location_providers.dart';
import '../domain/admin_area.dart';
import '../domain/selected_location.dart';

/// Lets the farmer choose, change or clear their district.
///
/// Districts come from the place data, so more districts appear without
/// changes here. Talukas and villages are added once verified official data
/// is available.
class LocationPickerScreen extends ConsumerWidget {
  const LocationPickerScreen({super.key});

  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.browse);
    }
  }

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    AdminArea district,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final name = district.name.resolve(
      Localizations.localeOf(context).languageCode,
    );
    await ref
        .read(selectedLocationProvider.notifier)
        .select(SelectedLocation(districtCode: district.code));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.locationSaved(name))));
    if (context.mounted) _leave(context);
  }

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    await ref.read(selectedLocationProvider.notifier).clear();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.locationCleared)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final areas = ref.watch(areaHierarchyProvider);
    final selected = ref.watch(selectedLocationProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.locationTitle),
        actions: const [LanguageButton()],
      ),
      body: SafeArea(
        child: switch ((areas, selected)) {
          (AsyncError(:final error), _) ||
          (_, AsyncError(:final error)) => ErrorView(
            error: error,
            onRetry: () {
              ref.invalidate(areaHierarchyProvider);
              ref.invalidate(selectedLocationProvider);
            },
          ),
          (AsyncData(value: final hierarchy), AsyncData(value: final chosen)) =>
            _DistrictList(
              districts: hierarchy.ofLevel(AreaLevel.district),
              chosenDistrict: chosen?.districtCode,
              onChoose: (district) => _choose(context, ref, district),
              onClear: chosen == null ? null : () => _clear(context, ref),
            ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _DistrictList extends StatelessWidget {
  const _DistrictList({
    required this.districts,
    required this.chosenDistrict,
    required this.onChoose,
    required this.onClear,
  });

  final List<AdminArea> districts;
  final String? chosenDistrict;
  final ValueChanged<AdminArea> onChoose;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            l10n.locationDistrictsOnly,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        for (final district in districts)
          _DistrictTile(
            name: district.name.resolve(language),
            selected: district.code == chosenDistrict,
            onTap: () => onChoose(district),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.locationSavedOnPhone,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
        if (onClear != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: onClear,
              icon: const Icon(Icons.location_off_outlined),
              label: Text(l10n.locationClear, textAlign: TextAlign.center),
            ),
          ),
      ],
    );
  }
}

class _DistrictTile extends StatelessWidget {
  const _DistrictTile({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      child: ListTile(
        minTileHeight: 56,
        leading: Icon(
          selected ? Icons.check_circle_rounded : Icons.circle_outlined,
          color: selected ? colors.primary : colors.onSurfaceVariant,
        ),
        title: Text(name),
        subtitle: selected ? Text(l10n.locationSelected) : null,
        selected: selected,
        onTap: onTap,
      ),
    );
  }
}

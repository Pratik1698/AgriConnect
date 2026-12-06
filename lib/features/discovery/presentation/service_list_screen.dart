import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../location/application/location_providers.dart';
import '../../location/domain/admin_area.dart';
import '../application/discovery_providers.dart';
import '../domain/service_category.dart';
import '../domain/service_listing.dart';
import 'service_filters_sheet.dart';
import 'widgets/area_names.dart';
import 'widgets/category_labels.dart';
import 'widgets/demo_notice.dart';
import 'widgets/listing_card.dart';
import 'widgets/login_action.dart';

/// Longest search text, in characters.
const int maxSearchLength = 100;

/// The listings of one category, with search and filters.
///
/// The search and filters are kept for the whole app session, so they are
/// still there after viewing details or logging in.
class ServiceListScreen extends ConsumerStatefulWidget {
  const ServiceListScreen({super.key, required this.category});

  final ServiceCategory category;

  @override
  ConsumerState<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends ConsumerState<ServiceListScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(serviceQueryProvider(widget.category)).text,
  );

  ServiceQueryController get _query =>
      ref.read(serviceQueryProvider(widget.category).notifier);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _retry() {
    ref
      ..invalidate(categoryListingsProvider(widget.category))
      ..invalidate(areaHierarchyProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = widget.category;
    final query = ref.watch(serviceQueryProvider(category));
    final results = ref.watch(serviceResultsProvider(category));
    final isDemo = ref.watch(serviceCatalogRepositoryProvider).isDemo;
    final chosenArea = ref.watch(selectedAreaCodeProvider);
    final areas = ref.watch(areaHierarchyProvider).value;
    final filterCount = activeFilterCount(query, chosenArea);

    // Keep the box in step when the query is reset (new location).
    ref.listen(serviceQueryProvider(category).select((q) => q.text), (_, text) {
      if (_search.text != text) _search.text = text;
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName(l10n, category)),
        actions: const [LanguageButton(), LoginAction()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (isDemo) ...[const DemoNotice(), const SizedBox(height: 12)],
            TextField(
              controller: _search,
              onChanged: _query.setText,
              textInputAction: TextInputAction.search,
              inputFormatters: [
                LengthLimitingTextInputFormatter(maxSearchLength),
              ],
              decoration: InputDecoration(
                hintText: l10n.listSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                border: const OutlineInputBorder(),
                suffixIcon: query.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.listSearchClear,
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _search.clear();
                          _query.setText('');
                        },
                      ),
              ),
            ),
            const SizedBox(height: 12),
            _AreaAndFilters(
              areaName: _areaName(query.areaCode, areas),
              filterCount: filterCount,
              onFilters: () => showServiceFilters(context, category),
            ),
            if (chosenArea == null) ...[
              const SizedBox(height: 8),
              _ChooseLocationHint(
                onTap: () => context.push(AppRoutes.browseLocation),
              ),
            ],
            const SizedBox(height: 12),
            ..._results(context, results, areas, query.text, filterCount),
          ],
        ),
      ),
    );
  }

  String? _areaName(String? code, AreaHierarchy? areas) {
    if (code == null || areas == null) return null;
    return areas
        .area(code)
        ?.name
        .resolve(Localizations.localeOf(context).languageCode);
  }

  List<Widget> _results(
    BuildContext context,
    AsyncValue<List<ServiceListing>> results,
    AreaHierarchy? areas,
    String text,
    int filterCount,
  ) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    switch (results) {
      case AsyncError(:final error):
        return [ErrorView(error: error, onRetry: _retry)];
      case AsyncData(value: final listings) when areas != null:
        if (listings.isEmpty) {
          final catalogueEmpty = ref.watch(
            categoryListingsProvider(widget.category)
                .select((v) => v.value?.isEmpty ?? false),
          );
          if (catalogueEmpty) {
            return [
              EmptyView(
                icon: Icons.inbox_outlined,
                message: l10n.listNoServicesYet,
              ),
            ];
          }
          // Offer the step most likely to bring results back.
          final (String?, VoidCallback?) action = filterCount > 0
              ? (l10n.filtersClear, _query.clearFilters)
              : text.trim().isNotEmpty
              ? (
                  l10n.listSearchClear,
                  () {
                    _search.clear();
                    _query.setText('');
                  },
                )
              : (null, null);
          return [
            EmptyView(
              icon: Icons.search_off_rounded,
              message: l10n.listNoMatches,
              actionLabel: action.$1,
              onAction: action.$2,
            ),
          ];
        }
        return [
          for (final listing in listings)
            ListingCard(
              listing: listing,
              areaNames: servedAreaNames(listing, areas, language),
              onTap: () =>
                  context.push(AppRoutes.service(widget.category, listing.id)),
            ),
        ];
      default:
        return const [
          Padding(padding: EdgeInsets.all(32), child: LoadingView()),
        ];
    }
  }
}

/// The district the list is limited to, and the Filters button.
class _AreaAndFilters extends StatelessWidget {
  const _AreaAndFilters({
    required this.areaName,
    required this.filterCount,
    required this.onFilters,
  });

  final String? areaName;
  final int filterCount;
  final VoidCallback onFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.place_outlined, color: theme.colorScheme.primary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                areaName == null
                    ? l10n.listAllDistricts
                    : l10n.listAreaLabel(areaName!),
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
        ),
        OutlinedButton.icon(
          onPressed: onFilters,
          icon: const Icon(Icons.tune_rounded),
          label: Text(
            filterCount == 0
                ? l10n.listFiltersButton
                : l10n.listFiltersButtonCount('$filterCount'),
          ),
        ),
      ],
    );
  }
}

class _ChooseLocationHint extends StatelessWidget {
  const _ChooseLocationHint({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.place_rounded),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.browseChooseLocationPrompt)),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

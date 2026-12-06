import 'package:flutter/material.dart';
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
import 'widgets/area_names.dart';
import 'widgets/category_labels.dart';
import 'widgets/demo_badge.dart';
import 'widgets/demo_notice.dart';
import 'widgets/login_action.dart';
import 'widgets/price_text.dart';

/// Read-only details of one listing.
///
/// Deliberately has no booking, request or contact action: service requests
/// come in a later phase, and nothing here may suggest otherwise.
class ServiceDetailsScreen extends ConsumerWidget {
  const ServiceDetailsScreen({
    super.key,
    required this.category,
    required this.listingId,
  });

  final ServiceCategory category;
  final String listingId;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.category(category));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final listing = ref.watch(serviceListingProvider(listingId));
    final areas = ref.watch(areaHierarchyProvider);

    final Widget body = switch ((listing, areas)) {
      (AsyncError(:final error), _) ||
      (_, AsyncError(:final error)) => ErrorView(
        error: error,
        onRetry: () => ref
          ..invalidate(serviceListingProvider(listingId))
          ..invalidate(areaHierarchyProvider),
      ),
      (AsyncData(value: final found), AsyncData(value: final hierarchy)) =>
        found == null || found.category != category
            ? EmptyView(
                icon: Icons.search_off_rounded,
                message: l10n.detailsNotFound,
                actionLabel: l10n.detailsBackToList,
                onAction: () => _back(context),
              )
            : _Details(listing: found, areas: hierarchy),
      _ => const LoadingView(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.detailsTitle),
        actions: const [LanguageButton(), LoginAction()],
      ),
      body: SafeArea(child: body),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.listing, required this.areas});

  final ServiceListing listing;
  final AreaHierarchy areas;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final availability = listing.availability;
    final areaNames = servedAreaNames(listing, areas, language);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (listing.isDemo) ...[
          const DemoNotice(),
          const SizedBox(height: 12),
          const Align(alignment: Alignment.centerLeft, child: DemoBadge()),
          const SizedBox(height: 12),
        ],
        Text(
          listing.title.resolve(language),
          style: theme.textTheme.headlineSmall,
        ),
        _Section(
          icon: categoryIcon(listing.category),
          title: l10n.detailsCategory,
          child: Text(categoryName(l10n, listing.category)),
        ),
        _Section(
          icon: Icons.description_outlined,
          title: l10n.detailsAbout,
          child: Text(listing.description.resolve(language)),
        ),
        _Section(
          icon: Icons.person_outline_rounded,
          title: l10n.detailsProvider,
          child: Text(listing.provider.displayName.resolve(language)),
        ),
        if (areaNames.isNotEmpty)
          _Section(
            icon: Icons.place_outlined,
            title: l10n.detailsAreas,
            child: Text(areaNames.join(', ')),
          ),
        _Section(
          icon: Icons.currency_rupee_rounded,
          title: l10n.detailsPrice,
          child: PriceText(
            pricing: listing.pricing,
            style: theme.textTheme.bodyLarge,
          ),
        ),
        _Section(
          icon: Icons.schedule_rounded,
          title: l10n.detailsAvailability,
          child: Text(
            availability?.resolve(language) ?? l10n.detailsAvailabilityMissing,
          ),
        ),
        _Section(
          icon: Icons.gpp_maybe_outlined,
          title: l10n.detailsVerification,
          child: Text(switch (listing.verification) {
            VerificationStatus.notVerified => l10n.detailsNotVerified,
          }),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                const SizedBox(height: 4),
                DefaultTextStyle.merge(
                  style: theme.textTheme.bodyLarge,
                  child: child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

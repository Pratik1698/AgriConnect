import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../location/application/location_providers.dart';
import '../../location/domain/admin_area.dart';
import '../application/discovery_providers.dart';
import '../domain/pricing.dart';
import '../domain/service_category.dart';
import '../domain/service_query.dart';
import 'widgets/price_text.dart';

/// Opens the filters of [category] in a bottom sheet.
Future<void> showServiceFilters(
  BuildContext context,
  ServiceCategory category,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => ServiceFiltersSheet(category: category),
);

/// Filters: district, price unit, price range and order.
///
/// Price range and price order need a price unit first, because prices in
/// different units cannot be compared. Changes apply with "Show results".
class ServiceFiltersSheet extends ConsumerStatefulWidget {
  const ServiceFiltersSheet({super.key, required this.category});

  final ServiceCategory category;

  @override
  ConsumerState<ServiceFiltersSheet> createState() =>
      _ServiceFiltersSheetState();
}

class _ServiceFiltersSheetState extends ConsumerState<ServiceFiltersSheet> {
  final _formKey = GlobalKey<FormState>();
  late ServiceQuery _initial;
  String? _areaCode;
  PriceUnit? _unit;
  ServiceSort _sort = ServiceSort.relevance;
  final _min = TextEditingController();
  final _max = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initial = ref.read(serviceQueryProvider(widget.category));
    _areaCode = _initial.areaCode;
    _unit = _initial.priceUnit;
    _sort = _initial.sort;
    _min.text = _initial.priceRange?.minRupees?.toString() ?? '';
    _max.text = _initial.priceRange?.maxRupees?.toString() ?? '';
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _changeUnit(PriceUnit? unit) {
    setState(() {
      _unit = unit;
      // The old range belonged to the old unit.
      _min.clear();
      _max.clear();
      if (unit == null) _sort = ServiceSort.relevance;
    });
  }

  int? _parse(String text) => text.isEmpty ? null : int.tryParse(text);

  String? _validateMin(String? _) {
    final min = _parse(_min.text);
    final max = _parse(_max.text);
    if (min != null && max != null && min > max) {
      return AppLocalizations.of(context).filtersMinAboveMax;
    }
    return null;
  }

  void _apply() {
    if (!_formKey.currentState!.validate()) return;
    final min = _parse(_min.text);
    final max = _parse(_max.text);
    ref
        .read(serviceQueryProvider(widget.category).notifier)
        .applyFilters(
          areaCode: _areaCode,
          priceUnit: _unit,
          priceRange: _unit == null || (min == null && max == null)
              ? null
              : PriceRange(minRupees: min, maxRupees: max),
          sort: _sort,
        );
    Navigator.of(context).pop();
  }

  void _clear() {
    ref.read(serviceQueryProvider(widget.category).notifier).clearFilters();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final districts =
        ref.watch(areaHierarchyProvider).value?.ofLevel(AreaLevel.district) ??
        const <AdminArea>[];
    final districtCodes = districts.map((d) => d.code).toSet();
    final hasUnit = _unit != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.listFiltersButton, style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                initialValue: districtCodes.contains(_areaCode)
                    ? _areaCode
                    : null,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.filtersDistrict,
                  prefixIcon: const Icon(Icons.place_outlined),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(child: Text(l10n.listAllDistricts)),
                  for (final district in districts)
                    DropdownMenuItem(
                      value: district.code,
                      child: Text(district.name.resolve(language)),
                    ),
                ],
                onChanged: (code) => setState(() => _areaCode = code),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PriceUnit?>(
                initialValue: _unit,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.filtersPriceUnit,
                  prefixIcon: const Icon(Icons.straighten_rounded),
                  border: const OutlineInputBorder(),
                  helperText: l10n.filtersPriceUnitHelp,
                  helperMaxLines: 4,
                ),
                items: [
                  DropdownMenuItem(child: Text(l10n.unitAny)),
                  for (final unit in PriceUnit.values.where((u) => u.hasAmount))
                    DropdownMenuItem(
                      value: unit,
                      child: Text(priceUnitName(l10n, unit)),
                    ),
                ],
                onChanged: _changeUnit,
              ),
              const SizedBox(height: 16),
              _PriceField(
                key: const ValueKey('min-price'),
                controller: _min,
                label: l10n.filtersMinPrice,
                enabled: hasUnit,
                validator: _validateMin,
              ),
              const SizedBox(height: 12),
              _PriceField(
                key: const ValueKey('max-price'),
                controller: _max,
                label: l10n.filtersMaxPrice,
                enabled: hasUnit,
              ),
              const SizedBox(height: 16),
              Text(l10n.filtersSort, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.filtersSortDefault),
                    selected: _sort == ServiceSort.relevance,
                    onSelected: (_) =>
                        setState(() => _sort = ServiceSort.relevance),
                  ),
                  ChoiceChip(
                    label: Text(l10n.filtersSortPriceLow),
                    selected: _sort == ServiceSort.priceLowToHigh,
                    onSelected: hasUnit
                        ? (_) =>
                              setState(() => _sort = ServiceSort.priceLowToHigh)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _apply,
                icon: const Icon(Icons.check_rounded),
                label: Text(l10n.filtersApply, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _clear,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: Text(l10n.filtersClear, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A whole-rupee amount: digits only, at most 7.
class _PriceField extends StatelessWidget {
  const _PriceField({
    super.key,
    required this.controller,
    required this.label,
    required this.enabled,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter('$maxPriceRupees'.length),
      ],
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.currency_rupee_rounded),
        border: const OutlineInputBorder(),
        errorMaxLines: 3,
      ),
    );
  }
}

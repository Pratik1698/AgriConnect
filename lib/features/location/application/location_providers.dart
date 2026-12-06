import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/application/account_providers.dart';
import '../../account/domain/account.dart';
import '../data/bundled_location_repository.dart';
import '../data/selected_location_store.dart';
import '../domain/admin_area.dart';
import '../domain/location_repository.dart';
import '../domain/selected_location.dart';

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => BundledLocationRepository(),
);

/// Every available place, checked for consistency.
final areaHierarchyProvider = FutureProvider<AreaHierarchy>(
  (ref) => ref.watch(locationRepositoryProvider).load(),
);

final selectedLocationStoreProvider = Provider<SelectedLocationStore>(
  (ref) => SelectedLocationStore(),
);

/// The location the farmer chose on this phone, or null if none.
///
/// Restored from encrypted storage at startup. A saved location that no
/// longer matches the place data (for example after a data update) is
/// removed, and the farmer is asked again. Changed only by the farmer's own
/// actions ([select], [clear]); never filled in automatically.
class SelectedLocationController extends AsyncNotifier<SelectedLocation?> {
  @override
  Future<SelectedLocation?> build() async {
    final areas = await ref.watch(areaHierarchyProvider.future);
    final store = ref.read(selectedLocationStoreProvider);
    final saved = await store.read();
    if (saved != null && !saved.isConsistentWith(areas)) {
      await store.clear();
      return null;
    }
    return saved;
  }

  /// Chooses [location] and saves it. Throws [ArgumentError] if it does not
  /// match the place data.
  Future<void> select(SelectedLocation location) async {
    final areas = await ref.read(areaHierarchyProvider.future);
    if (!location.isConsistentWith(areas)) {
      throw ArgumentError.value(location, 'location', 'Unknown place');
    }
    state = AsyncData(location);
    await ref.read(selectedLocationStoreProvider).write(location);
  }

  /// Forgets the chosen location on this phone.
  Future<void> clear() async {
    state = const AsyncData(null);
    await ref.read(selectedLocationStoreProvider).clear();
  }
}

final selectedLocationProvider =
    AsyncNotifierProvider<SelectedLocationController, SelectedLocation?>(
      SelectedLocationController.new,
    );

/// The district from the signed-in farmer's profile, offered as a
/// suggestion while no location is chosen on this phone. Null otherwise.
///
/// Only while the app is in farmer mode: never for provider-only accounts,
/// nor for accounts with both roles while they are in provider mode.
/// Only a suggestion: it is applied only if the farmer confirms it.
final profileLocationSuggestionProvider = Provider<SelectedLocation?>((ref) {
  if (ref.watch(activeRoleProvider) != AppRole.farmer) return null;
  final saved = ref.watch(selectedLocationProvider);
  if (saved is! AsyncData<SelectedLocation?> || saved.value != null) {
    return null;
  }
  final district = ref.watch(
    currentAccountProvider.select((a) => a?.profile.district),
  );
  final areas = ref.watch(areaHierarchyProvider).value;
  if (district == null || areas == null) return null;
  final suggestion = SelectedLocation(districtCode: district.code);
  return suggestion.isConsistentWith(areas) ? suggestion : null;
});

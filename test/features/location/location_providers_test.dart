import 'package:agriconnect/core/storage/preferences.dart';
import 'package:agriconnect/features/account/application/account_providers.dart';
import 'package:agriconnect/features/account/data/active_role_store.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/location/application/location_providers.dart';
import 'package:agriconnect/features/location/data/selected_location_store.dart';
import 'package:agriconnect/features/location/domain/selected_location.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/location_fixture.dart';

Account _account(
  District? district, {
  Set<AppRole> roles = const {AppRole.farmer},
}) => Account(
  profile: UserProfile(
    id: 'u1',
    displayName: 'Ramesh',
    district: district,
    preferredLanguage: AppLanguage.mr,
  ),
  roles: roles,
);

void main() {
  const key = SelectedLocationStore.storageKey;

  // The real five districts, read from the app's data file.
  ProviderContainer start({Map<String, String> saved = const {}}) {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({...saved});
    final container = ProviderContainer(retry: (_, _) => null);
    addTearDown(container.dispose);
    container.listen(selectedLocationProvider, (_, _) {});
    return container;
  }

  Future<String?> stored() => const FlutterSecureStorage().read(key: key);

  test('restores the saved location', () async {
    final container = start(saved: {key: '{"v":1,"district":"satara"}'});
    expect(
      await container.read(selectedLocationProvider.future),
      SelectedLocation(districtCode: 'satara'),
    );
  });

  test('a saved place that no longer exists is removed', () async {
    final container = start(saved: {key: '{"v":1,"district":"nashik"}'});
    expect(await container.read(selectedLocationProvider.future), isNull);
    expect(await stored(), isNull);
  });

  test('a damaged saved value is removed', () async {
    final container = start(saved: {key: 'garbage'});
    expect(await container.read(selectedLocationProvider.future), isNull);
    expect(await stored(), isNull);
  });

  test('select saves; a restart restores it', () async {
    final container = start();
    expect(await container.read(selectedLocationProvider.future), isNull);
    await container
        .read(selectedLocationProvider.notifier)
        .select(SelectedLocation(districtCode: 'kolhapur'));
    expect(
      container.read(selectedLocationProvider).value,
      SelectedLocation(districtCode: 'kolhapur'),
    );

    final restarted = ProviderContainer(retry: (_, _) => null);
    addTearDown(restarted.dispose);
    expect(
      await restarted.read(selectedLocationProvider.future),
      SelectedLocation(districtCode: 'kolhapur'),
    );
  });

  test('select refuses a place that is not in the data', () async {
    final container = start();
    await container.read(selectedLocationProvider.future);
    await expectLater(
      container
          .read(selectedLocationProvider.notifier)
          .select(SelectedLocation(districtCode: 'nashik')),
      throwsArgumentError,
    );
    expect(container.read(selectedLocationProvider).value, isNull);
  });

  test('clear forgets the location on this phone', () async {
    final container = start(saved: {key: '{"v":1,"district":"pune"}'});
    await container.read(selectedLocationProvider.future);
    await container.read(selectedLocationProvider.notifier).clear();
    expect(container.read(selectedLocationProvider).value, isNull);
    expect(await stored(), isNull);
  });

  test('the location does not depend on who is signed in (kept after '
      'sign-out)', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({
      key: '{"v":1,"district":"pune"}',
    });
    final signedIn = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        currentAccountProvider.overrideWithValue(_account(District.sangli)),
      ],
    );
    addTearDown(signedIn.dispose);
    expect(
      await signedIn.read(selectedLocationProvider.future),
      SelectedLocation(districtCode: 'pune'),
    );
    signedIn.dispose();

    final signedOut = ProviderContainer(
      retry: (_, _) => null,
      overrides: [currentAccountProvider.overrideWithValue(null)],
    );
    addTearDown(signedOut.dispose);
    expect(
      await signedOut.read(selectedLocationProvider.future),
      SelectedLocation(districtCode: 'pune'),
    );
  });

  group('profile district suggestion', () {
    /// [activeRole] is the mode saved on the phone (the app's mode switch).
    Future<ProviderContainer> withAccount(
      Account? account, {
      Map<String, String> saved = const {},
      AppRole? activeRole,
    }) async {
      TestWidgetsFlutterBinding.ensureInitialized();
      FlutterSecureStorage.setMockInitialValues({...saved});
      SharedPreferences.setMockInitialValues({
        if (activeRole != null) ActiveRoleStore.keyFor('u1'): activeRole.code,
      });
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          currentAccountProvider.overrideWithValue(account),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(container.dispose);
      container.listen(profileLocationSuggestionProvider, (_, _) {});
      return container;
    }

    test('offered when no location is saved', () async {
      final container = await withAccount(_account(District.solapur));
      await container.read(selectedLocationProvider.future);
      expect(
        container.read(profileLocationSuggestionProvider),
        SelectedLocation(districtCode: 'solapur'),
      );
      // Only a suggestion: nothing is saved.
      expect(container.read(selectedLocationProvider).value, isNull);
      expect(await stored(), isNull);
    });

    test('not offered when a location is already saved', () async {
      final container = await withAccount(
        _account(District.solapur),
        saved: {key: '{"v":1,"district":"pune"}'},
      );
      await container.read(selectedLocationProvider.future);
      expect(container.read(profileLocationSuggestionProvider), isNull);
      expect(
        container.read(selectedLocationProvider).value,
        SelectedLocation(districtCode: 'pune'),
      );
    });

    test(
      'not offered when signed out or the profile has no district',
      () async {
        for (final account in [null, _account(null)]) {
          final container = await withAccount(account);
          await container.read(selectedLocationProvider.future);
          expect(container.read(profileLocationSuggestionProvider), isNull);
        }
      },
    );

    test('farmer-only account: offered', () async {
      final container = await withAccount(_account(District.satara));
      await container.read(selectedLocationProvider.future);
      expect(container.read(activeRoleProvider), AppRole.farmer);
      expect(
        container.read(profileLocationSuggestionProvider),
        SelectedLocation(districtCode: 'satara'),
      );
    });

    test('provider-only account: never offered', () async {
      final container = await withAccount(
        _account(District.satara, roles: const {AppRole.serviceProvider}),
      );
      await container.read(selectedLocationProvider.future);
      expect(container.read(activeRoleProvider), AppRole.serviceProvider);
      expect(container.read(profileLocationSuggestionProvider), isNull);
    });

    group('account with both roles', () {
      const both = {AppRole.farmer, AppRole.serviceProvider};

      test('farmer mode: offered', () async {
        final container = await withAccount(
          _account(District.satara, roles: both),
          activeRole: AppRole.farmer,
        );
        await container.read(selectedLocationProvider.future);
        expect(
          container.read(profileLocationSuggestionProvider),
          SelectedLocation(districtCode: 'satara'),
        );
      });

      test('provider mode: not offered', () async {
        final container = await withAccount(
          _account(District.satara, roles: both),
          activeRole: AppRole.serviceProvider,
        );
        await container.read(selectedLocationProvider.future);
        expect(container.read(profileLocationSuggestionProvider), isNull);
      });

      test('switching mode shows or hides it', () async {
        final container = await withAccount(
          _account(District.satara, roles: both),
          activeRole: AppRole.serviceProvider,
        );
        await container.read(selectedLocationProvider.future);
        expect(container.read(profileLocationSuggestionProvider), isNull);
        await container
            .read(activeRoleProvider.notifier)
            .select(AppRole.farmer);
        expect(
          container.read(profileLocationSuggestionProvider),
          SelectedLocation(districtCode: 'satara'),
        );
        await container
            .read(activeRoleProvider.notifier)
            .select(AppRole.serviceProvider);
        expect(container.read(profileLocationSuggestionProvider), isNull);
      });
    });

    test('disappears once the farmer chooses a location', () async {
      final container = await withAccount(_account(District.solapur));
      await container.read(selectedLocationProvider.future);
      await container
          .read(selectedLocationProvider.notifier)
          .select(SelectedLocation(districtCode: 'sangli'));
      expect(container.read(profileLocationSuggestionProvider), isNull);
    });

    test('a district missing from the place data is not suggested', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          currentAccountProvider.overrideWithValue(_account(District.pune)),
          sharedPreferencesProvider.overrideWithValue(preferences),
          areaHierarchyProvider.overrideWith((ref) async => testHierarchy()),
        ],
      );
      addTearDown(container.dispose);
      FlutterSecureStorage.setMockInitialValues({});
      container.listen(profileLocationSuggestionProvider, (_, _) {});
      await container.read(selectedLocationProvider.future);
      expect(container.read(profileLocationSuggestionProvider), isNull);
    });
  });
}

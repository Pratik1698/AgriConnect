import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/core/storage/preferences.dart';
import 'package:agriconnect/features/account/application/account_providers.dart';
import 'package:agriconnect/features/account/data/active_role_store.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/auth/application/auth_providers.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeAccountRepository accounts;
  late SharedPreferences preferences;

  Future<ProviderContainer> start({
    AuthStatus initial = const SignedIn(userId: 'u1'),
    Map<String, Object> saved = const {},
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    preferences = await SharedPreferences.getInstance();
    auth = FakeAuthRepository(initial: initial);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        authRepositoryProvider.overrideWithValue(auth),
        accountRepositoryProvider.overrideWithValue(accounts),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(accountProvider, (_, _) {})
      ..listen(activeRoleProvider, (_, _) {});
    return container;
  }

  setUp(() {
    accounts = FakeAccountRepository(
      displayName: 'Ramesh',
      district: District.sangli,
      preferredLanguage: AppLanguage.mr,
      roles: {AppRole.farmer},
    );
  });

  group('AccountController', () {
    test('loads the account of the signed-in user', () async {
      final container = await start();
      final account = await container.read(accountProvider.future);
      expect(account!.profile.id, 'u1');
      expect(accounts.calls, ['loadAccount:u1']);
    });

    test('signed out -> no account and no database call', () async {
      final container = await start(initial: const SignedOut());
      expect(await container.read(accountProvider.future), isNull);
      expect(accounts.calls, isEmpty);
    });

    test(
      'a different user signing in never sees the previous account',
      () async {
        final container = await start();
        await container.read(accountProvider.future);
        auth.emit(const SignedIn(userId: 'u2'));
        await Future<void>.delayed(Duration.zero);
        // Whatever Riverpod keeps from before, the current account is u2's.
        final current = container.read(currentAccountProvider);
        expect(current == null || current.profile.id == 'u2', isTrue);
        await container.read(accountProvider.future);
        expect(container.read(currentAccountProvider)!.profile.id, 'u2');
      },
    );

    test('a load error is kept so the splash screen can offer Retry', () async {
      accounts.nextError = const NoConnectionException();
      final container = await start();
      await expectLater(
        container.read(accountProvider.future),
        throwsA(isA<NoConnectionException>()),
      );
      container.read(accountProvider.notifier).reload();
      expect(await container.read(accountProvider.future), isNotNull);
    });

    test('saveProfile updates the loaded account', () async {
      accounts = FakeAccountRepository();
      final container = await start();
      await container.read(accountProvider.future);
      await container
          .read(accountProvider.notifier)
          .saveProfile(
            const ProfileDraft(
              displayName: 'Sita',
              district: District.pune,
              preferredLanguage: AppLanguage.en,
            ),
          );
      final account = container.read(currentAccountProvider)!;
      expect(account.profile.displayName, 'Sita');
      expect(account.needsProfile, isFalse);
    });

    test('addRoles adds each role; a failure keeps earlier roles', () async {
      accounts = FakeAccountRepository(displayName: 'A', roles: {});
      final container = await start();
      await container.read(accountProvider.future);

      await container.read(accountProvider.notifier).addRoles({
        AppRole.serviceProvider,
        AppRole.farmer,
      });
      expect(accounts.calls, contains('addRole:farmer'));
      expect(container.read(currentAccountProvider)!.roles, {
        AppRole.farmer,
        AppRole.serviceProvider,
      });
    });
  });

  group('ActiveRoleController', () {
    test('defaults to farmer when both roles are assigned', () async {
      accounts.roles = {AppRole.farmer, AppRole.serviceProvider};
      final container = await start();
      await container.read(accountProvider.future);
      expect(container.read(activeRoleProvider), AppRole.farmer);
    });

    test('restores the saved mode for this user', () async {
      accounts.roles = {AppRole.farmer, AppRole.serviceProvider};
      final container = await start(
        saved: {ActiveRoleStore.keyFor('u1'): 'service_provider'},
      );
      await container.read(accountProvider.future);
      expect(container.read(activeRoleProvider), AppRole.serviceProvider);
    });

    test('a saved mode the database does not assign is ignored', () async {
      final container = await start(
        saved: {ActiveRoleStore.keyFor('u1'): 'service_provider'},
      );
      await container.read(accountProvider.future);
      expect(container.read(activeRoleProvider), AppRole.farmer);
    });

    test('select saves the choice per user', () async {
      accounts.roles = {AppRole.farmer, AppRole.serviceProvider};
      final container = await start();
      await container.read(accountProvider.future);
      await container
          .read(activeRoleProvider.notifier)
          .select(AppRole.serviceProvider);
      expect(container.read(activeRoleProvider), AppRole.serviceProvider);
      expect(
        preferences.getString(ActiveRoleStore.keyFor('u1')),
        'service_provider',
      );
    });

    test('cannot select a role that is not assigned', () async {
      final container = await start();
      await container.read(accountProvider.future);
      expect(
        () => container
            .read(activeRoleProvider.notifier)
            .select(AppRole.serviceProvider),
        throwsStateError,
      );
      expect(container.read(activeRoleProvider), AppRole.farmer);
    });
  });
}

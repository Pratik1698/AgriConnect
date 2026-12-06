import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backend/supabase_providers.dart';
import '../../../core/storage/preferences.dart';
import '../../auth/application/auth_providers.dart';
import '../data/active_role_store.dart';
import '../data/supabase_account_repository.dart';
import '../domain/account.dart';
import '../domain/account_repository.dart';

/// The account repository, or null when the build has no backend.
final accountRepositoryProvider = Provider<AccountRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseAccountRepository(client);
});

/// The signed-in user's profile and roles, loaded from the database.
///
/// Null when nobody is signed in. Reloads when a different user signs in.
class AccountController extends AsyncNotifier<Account?> {
  @override
  Future<Account?> build() async {
    final userId = ref.watch(authStatusProvider.select((s) => s.userId));
    final repository = ref.watch(accountRepositoryProvider);
    if (userId == null || repository == null) return null;
    return repository.loadAccount(userId);
  }

  /// Saves the profile form. Throws an `AppException` on failure; the
  /// loaded account stays unchanged.
  Future<void> saveProfile(ProfileDraft draft) async {
    final account = _requireAccount();
    final saved = await _repository.saveProfile(account.profile.id, draft);
    if (!ref.mounted) return;
    state = AsyncData(_latestOr(account).copyWith(profile: saved));
  }

  /// Adds each of [roles] to the account. Roles added before a failure are
  /// kept and shown; the failure is then rethrown.
  Future<void> addRoles(Set<AppRole> roles) async {
    final account = _requireAccount();
    Set<AppRole>? assigned;
    try {
      for (final role in AppRole.values.where(roles.contains)) {
        assigned = await _repository.addRole(role);
      }
    } finally {
      if (assigned != null && ref.mounted) {
        state = AsyncData(_latestOr(account).copyWith(roles: assigned));
      }
    }
  }

  /// Loads the account again, for example after an error.
  void reload() => ref.invalidateSelf();

  Account _requireAccount() {
    final account = accountOf(state, ref.read(authStatusProvider).userId);
    if (account == null) throw StateError('No account is loaded');
    return account;
  }

  Account _latestOr(Account fallback) => state.value ?? fallback;

  AccountRepository get _repository {
    final repository = ref.read(accountRepositoryProvider);
    if (repository == null) {
      throw StateError('No backend is configured for this build');
    }
    return repository;
  }
}

final accountProvider = AsyncNotifierProvider<AccountController, Account?>(
  AccountController.new,
);

/// The loaded account if it belongs to [userId], otherwise null.
///
/// While the account reloads (for example right after a different user
/// signs in), Riverpod still offers the previous value. This check makes
/// sure one user's account is never used for another user.
Account? accountOf(AsyncValue<Account?> value, String? userId) {
  final account = value.value;
  if (account == null || userId == null) return null;
  return account.profile.id == userId ? account : null;
}

/// The signed-in user's loaded account, or null.
final currentAccountProvider = Provider<Account?>((ref) {
  final userId = ref.watch(authStatusProvider.select((s) => s.userId));
  return accountOf(ref.watch(accountProvider), userId);
});

final activeRoleStoreProvider = Provider<ActiveRoleStore>(
  (ref) => ActiveRoleStore(ref.watch(sharedPreferencesProvider)),
);

/// The mode the app is shown in: one of the roles the database assigns.
///
/// Null while no account is loaded or no role is assigned yet.
class ActiveRoleController extends Notifier<AppRole?> {
  @override
  AppRole? build() {
    final account = ref.watch(currentAccountProvider);
    if (account == null) return null;
    final saved = ref.read(activeRoleStoreProvider).read(account.profile.id);
    return resolveActiveRole(account.roles, saved);
  }

  /// Switches to [role]. Only roles the database assigned can be chosen.
  Future<void> select(AppRole role) async {
    final account = ref.read(currentAccountProvider);
    if (account == null || !account.roles.contains(role)) {
      throw StateError('Role $role is not assigned to this account');
    }
    state = role;
    await ref.read(activeRoleStoreProvider).write(account.profile.id, role);
  }
}

final activeRoleProvider = NotifierProvider<ActiveRoleController, AppRole?>(
  ActiveRoleController.new,
);

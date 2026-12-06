import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backend/supabase_providers.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/storage/preferences.dart';
import '../data/pending_recovery_store.dart';
import '../data/supabase_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_status.dart';

/// The auth repository, or null when the build has no backend.
final authRepositoryProvider = Provider<AuthRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return null;
  return SupabaseAuthRepository(
    client.auth,
    pkceStorage: ref.watch(pkceVerifierStorageProvider),
  );
});

/// Tracks whether someone is signed in. The router follows this.
class AuthStatusController extends Notifier<AuthStatus> {
  @override
  AuthStatus build() {
    final repository = ref.watch(authRepositoryProvider);
    if (repository == null) return const SignedOut();

    final subscription = repository.statusChanges().listen(
      (incoming) => _update(nextAuthStatus(state, incoming)),
      onError: _onError,
    );
    ref.onDispose(subscription.cancel);

    // Supabase has already restored the stored session at this point.
    final initial = restorePendingRecovery(
      repository.currentStatus,
      _recoveryStore.read(),
    );
    _rememberRecovery(initial);
    return initial;
  }

  PendingRecoveryStore get _recoveryStore =>
      ref.read(pendingRecoveryStoreProvider);

  void _update(AuthStatus next) {
    state = next;
    _rememberRecovery(next);
  }

  /// Keeps the saved "password reset pending" marker in step with [status]:
  /// saved while recovering, removed in every other state.
  void _rememberRecovery(AuthStatus status) {
    final pending = pendingRecoveryUserId(status);
    final saved = _recoveryStore.read();
    if (pending == saved) return;
    unawaited(
      pending == null ? _recoveryStore.clear() : _recoveryStore.save(pending),
    );
  }

  void _onError(Object error) {
    if (error is AuthFailureException) {
      ref.read(authNoticeProvider.notifier).show(error.reason);
    }
  }

  /// Saves [newPassword], then signs the account out everywhere, including
  /// this phone. The user must sign in again with the new password.
  ///
  /// If the password cannot be saved, this throws and the user stays on
  /// the reset screen. Once it is saved, the user always ends signed out
  /// here: Supabase already ends the account's other sessions when the
  /// password changes, and [AuthRepository.signOutEverywhere] revokes the
  /// rest, including the recovery session itself.
  Future<void> completePasswordReset(String newPassword) async {
    final repository = _repository;
    await repository.updatePassword(newPassword);
    try {
      await repository.signOutEverywhere();
    } on Object {
      // Server not reached. The new password is saved; make sure this
      // phone is signed out (Supabase normally removed it already).
      if (repository.currentStatus is! SignedOut) {
        try {
          await repository.signOut();
        } on Object {
          // Nothing more can be done offline.
        }
      }
    } finally {
      _update(const SignedOut());
    }
  }

  /// Signs out. The router then shows the login screen.
  Future<void> signOut() async {
    await _repository.signOut();
    _update(const SignedOut());
  }

  AuthRepository get _repository {
    final repository = ref.read(authRepositoryProvider);
    if (repository == null) {
      throw StateError('No backend is configured for this build');
    }
    return repository;
  }
}

/// Where an unfinished password reset is remembered across restarts.
final pendingRecoveryStoreProvider = Provider<PendingRecoveryStore>(
  (ref) => PendingRecoveryStore(ref.watch(sharedPreferencesProvider)),
);

final authStatusProvider = NotifierProvider<AuthStatusController, AuthStatus>(
  AuthStatusController.new,
);

/// A one-off auth message that is not tied to a screen action, such as an
/// expired email link. The app shows it once, then clears it.
class AuthNoticeController extends Notifier<AuthFailureReason?> {
  @override
  AuthFailureReason? build() => null;

  void show(AuthFailureReason reason) => state = reason;

  void clear() => state = null;
}

final authNoticeProvider =
    NotifierProvider<AuthNoticeController, AuthFailureReason?>(
      AuthNoticeController.new,
    );

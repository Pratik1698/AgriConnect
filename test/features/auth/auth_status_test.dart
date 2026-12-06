import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/core/storage/preferences.dart';
import 'package:agriconnect/features/auth/application/auth_providers.dart';
import 'package:agriconnect/features/auth/data/pending_recovery_store.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  const a = SignedIn(userId: 'a', email: 'a@example.com');
  const recoveringA = RecoveringPassword(userId: 'a', email: 'a@example.com');
  const b = SignedIn(userId: 'b');

  group('nextAuthStatus', () {
    test('follows normal changes', () {
      expect(nextAuthStatus(const SignedOut(), a), a);
      expect(nextAuthStatus(a, const SignedOut()), const SignedOut());
      expect(nextAuthStatus(a, recoveringA), recoveringA);
    });

    test('recovery is sticky for the same user', () {
      // e.g. token refreshed or user updated while on the reset screen
      expect(nextAuthStatus(recoveringA, a), recoveringA);
    });

    test('recovery ends on sign-out or a different user', () {
      expect(nextAuthStatus(recoveringA, const SignedOut()), const SignedOut());
      expect(nextAuthStatus(recoveringA, b), b);
    });

    test('restorePendingRecovery: only for the same restored user', () {
      expect(restorePendingRecovery(a, 'a'), recoveringA);
      expect(restorePendingRecovery(a, null), a);
      expect(restorePendingRecovery(a, 'b'), a);
      expect(restorePendingRecovery(const SignedOut(), 'a'), const SignedOut());
    });
  });

  group('AuthStatusController', () {
    late FakeAuthRepository repository;
    late ProviderContainer container;
    late SharedPreferences preferences;

    /// Starts the controller like an app start: [restored] is the session
    /// Supabase restored, [saved] the settings stored on the phone.
    Future<void> start({
      AuthStatus restored = a,
      Map<String, Object> saved = const {},
    }) async {
      SharedPreferences.setMockInitialValues(saved);
      preferences = await SharedPreferences.getInstance();
      repository = FakeAuthRepository(initial: restored);
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      container.listen(authStatusProvider, (_, _) {});
    }

    String? savedRecovery() =>
        preferences.getString(PendingRecoveryStore.storageKey);

    setUp(start);

    test('starts with the restored session', () {
      expect(container.read(authStatusProvider), a);
    });

    test('follows backend changes, including session expiry', () async {
      repository.emit(const SignedOut());
      await Future<void>.delayed(Duration.zero);
      expect(container.read(authStatusProvider), const SignedOut());
    });

    test('password recovery stays until the new password is saved', () async {
      repository.emit(recoveringA);
      await Future<void>.delayed(Duration.zero);
      repository.emit(a); // token refresh
      await Future<void>.delayed(Duration.zero);
      expect(container.read(authStatusProvider), recoveringA);

      await container
          .read(authStatusProvider.notifier)
          .completePasswordReset('newpass123');
      // F7: the saved password ends every session, this one included.
      expect(repository.calls, ['updatePassword', 'signOutEverywhere']);
      expect(container.read(authStatusProvider), const SignedOut());
    });

    test('server unreachable after the password was saved: still signed '
        'out here, no error shown', () async {
      await start(saved: {PendingRecoveryStore.storageKey: 'a'});
      repository.signOutEverywhereFails = true;
      await container
          .read(authStatusProvider.notifier)
          .completePasswordReset('newpass123');
      expect(container.read(authStatusProvider), const SignedOut());
      expect(repository.currentStatus, const SignedOut());
      expect(savedRecovery(), isNull);
    });

    test('a failed password update keeps the user in recovery', () async {
      repository.emit(recoveringA);
      await Future<void>.delayed(Duration.zero);
      repository.nextError = const AuthFailureException(
        AuthFailureReason.samePassword,
      );
      await expectLater(
        container
            .read(authStatusProvider.notifier)
            .completePasswordReset('same1234'),
        throwsA(isA<AuthFailureException>()),
      );
      expect(container.read(authStatusProvider), recoveringA);
      // Nothing is signed out when the password was not saved.
      expect(repository.calls, isNot(contains('signOutEverywhere')));
    });

    test('sign-out returns to SignedOut', () async {
      await container.read(authStatusProvider.notifier).signOut();
      expect(container.read(authStatusProvider), const SignedOut());
    });

    test('a bad email link becomes a one-off notice', () async {
      repository.emitError(
        const AuthFailureException(AuthFailureReason.linkInvalid),
      );
      await Future<void>.delayed(Duration.zero);
      expect(container.read(authNoticeProvider), AuthFailureReason.linkInvalid);
      expect(container.read(authStatusProvider), a);
    });

    group('unfinished password reset survives an app restart', () {
      test('a recovery link marks the reset as pending', () async {
        repository.emit(recoveringA);
        await Future<void>.delayed(Duration.zero);
        expect(savedRecovery(), 'a');
      });

      test('restart: the same user is sent back to the reset', () async {
        await start(saved: {PendingRecoveryStore.storageKey: 'a'});
        expect(container.read(authStatusProvider), recoveringA);
        // The replayed initial session does not end the recovery.
        repository.emit(a);
        await Future<void>.delayed(Duration.zero);
        expect(container.read(authStatusProvider), recoveringA);
      });

      test('saving the new password clears the marker', () async {
        await start(saved: {PendingRecoveryStore.storageKey: 'a'});
        await container
            .read(authStatusProvider.notifier)
            .completePasswordReset('shetkari2');
        expect(container.read(authStatusProvider), const SignedOut());
        expect(savedRecovery(), isNull);
      });

      test('a failed password update keeps the marker', () async {
        await start(saved: {PendingRecoveryStore.storageKey: 'a'});
        repository.nextError = const NoConnectionException();
        await expectLater(
          container
              .read(authStatusProvider.notifier)
              .completePasswordReset('shetkari2'),
          throwsA(isA<NoConnectionException>()),
        );
        expect(savedRecovery(), 'a');
      });

      test('signing out clears the marker', () async {
        await start(saved: {PendingRecoveryStore.storageKey: 'a'});
        await container.read(authStatusProvider.notifier).signOut();
        expect(savedRecovery(), isNull);
      });

      test('session expiry clears the marker', () async {
        await start(saved: {PendingRecoveryStore.storageKey: 'a'});
        repository.emit(const SignedOut());
        await Future<void>.delayed(Duration.zero);
        expect(savedRecovery(), isNull);
      });

      test('a marker of another user is ignored and removed', () async {
        await start(saved: {PendingRecoveryStore.storageKey: 'b'});
        expect(container.read(authStatusProvider), a);
        expect(savedRecovery(), isNull);
      });

      test('no restored session: stale marker removed', () async {
        await start(
          restored: const SignedOut(),
          saved: {PendingRecoveryStore.storageKey: 'a'},
        );
        expect(container.read(authStatusProvider), const SignedOut());
        expect(savedRecovery(), isNull);
      });
    });

    test('without a backend the status is SignedOut', () {
      final unconfigured = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(null)],
      );
      addTearDown(unconfigured.dispose);
      expect(unconfigured.read(authStatusProvider), const SignedOut());
    });
  });
}

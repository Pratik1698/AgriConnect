import 'package:agriconnect/app/login_return.dart';
import 'package:agriconnect/core/storage/preferences.dart';
import 'package:agriconnect/features/auth/application/auth_providers.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_repositories.dart';

void main() {
  group('isSafeReturnPath', () {
    test('accepts browse screens below the farmer home', () {
      for (final path in [
        '/browse/location',
        '/browse/category/consultants',
        '/browse/category/drone-spraying/service/demo-drone-spraying-1',
        '/browse/category/consultants/service/1f0c2a9e-4b7d',
      ]) {
        expect(isSafeReturnPath(path), isTrue, reason: path);
      }
    });

    test('refuses everything else', () {
      for (final path in [
        null,
        '',
        '/browse',
        '/browse/',
        '/home',
        '/account',
        '/account/edit-profile',
        '/login',
        '/reset-password',
        '/browser/x',
        'browse/location',
        'https://example.com/browse/location',
        'in.teamkrushimitra.agriconnect://auth-callback?code=x',
        '//example.com/browse/location',
        '/browse//location',
        '/browse/../account',
        '/browse/category/x?code=1',
        '/browse/category/x#frag',
        '/browse/category/X',
        '/browse/category/x y',
        '/browse/${'a' * maxReturnPathLength}',
      ]) {
        expect(isSafeReturnPath(path), isFalse, reason: path);
      }
    });
  });

  group('LoginReturnController', () {
    late FakeAuthRepository auth;

    Future<ProviderContainer> start() async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      auth = FakeAuthRepository();
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authRepositoryProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);
      container.listen(loginReturnProvider, (_, _) {});
      return container;
    }

    const path = '/browse/category/consultants';

    test('remembers a safe path; an unsafe one clears it', () async {
      final container = await start();
      container.read(loginReturnProvider.notifier).remember(path);
      expect(container.read(loginReturnProvider), path);
      container.read(loginReturnProvider.notifier).remember('/account');
      expect(container.read(loginReturnProvider), isNull);
    });

    test('kept through sign-in, used once', () async {
      final container = await start();
      container.read(loginReturnProvider.notifier).remember(path);
      auth.emit(const SignedIn(userId: 'u1'));
      await Future<void>.delayed(Duration.zero);
      expect(container.read(loginReturnProvider), path);

      container.read(loginReturnProvider.notifier).consume('/other');
      expect(container.read(loginReturnProvider), path);
      container.read(loginReturnProvider.notifier).consume(path);
      expect(container.read(loginReturnProvider), isNull);
    });

    test('cleared on sign-out', () async {
      final container = await start();
      container.read(loginReturnProvider.notifier).remember(path);
      auth.emit(const SignedIn(userId: 'u1'));
      await Future<void>.delayed(Duration.zero);
      auth.emit(const SignedOut());
      await Future<void>.delayed(Duration.zero);
      expect(container.read(loginReturnProvider), isNull);
    });

    test('cleared when a password reset starts', () async {
      final container = await start();
      container.read(loginReturnProvider.notifier).remember(path);
      auth.emit(const RecoveringPassword(userId: 'u1'));
      await Future<void>.delayed(Duration.zero);
      expect(container.read(loginReturnProvider), isNull);
    });
  });
}

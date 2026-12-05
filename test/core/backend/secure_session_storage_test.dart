import 'package:agriconnect/app/app_config.dart';
import 'package:agriconnect/core/backend/secure_session_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store whose reads and writes fail, like a damaged Android Keystore.
class _BrokenStorage extends FlutterSecureStorage {
  _BrokenStorage({this.deleteAlsoFails = false});

  final bool deleteAlsoFails;
  final List<String> deletedKeys = [];

  static PlatformException _failure() =>
      PlatformException(code: 'Exception', message: 'Failed to unwrap key');

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw _failure();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw _failure();

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    deletedKeys.add(key);
    if (deleteAlsoFails) throw _failure();
  }
}

void main() {
  const session = '{"access_token":"a","refresh_token":"r"}';

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('normal storage', () {
    test('starts empty', () async {
      final storage = SecureSessionStorage(environment: AppEnvironment.dev);
      await storage.initialize();
      expect(await storage.hasAccessToken(), isFalse);
      expect(await storage.accessToken(), isNull);
    });

    test('saves, reads and removes the session', () async {
      final storage = SecureSessionStorage(environment: AppEnvironment.dev);
      await storage.persistSession(session);
      expect(await storage.hasAccessToken(), isTrue);
      expect(await storage.accessToken(), session);

      await storage.removePersistedSession();
      expect(await storage.hasAccessToken(), isFalse);
      expect(await storage.accessToken(), isNull);
    });

    test('stores under the environment-specific key', () async {
      await SecureSessionStorage(environment: AppEnvironment.dev)
          .persistSession(session);
      final raw = await const FlutterSecureStorage().read(
        key: 'agriconnect.supabase.session.dev',
      );
      expect(raw, session);
    });
  });

  group('environments are separate', () {
    test('dev and prod use different keys', () {
      expect(
        SecureSessionStorage.keyFor(AppEnvironment.dev),
        isNot(SecureSessionStorage.keyFor(AppEnvironment.prod)),
      );
    });

    test('a dev session is never visible to a prod build', () async {
      await SecureSessionStorage(environment: AppEnvironment.dev)
          .persistSession(session);
      final prod = SecureSessionStorage(environment: AppEnvironment.prod);
      expect(await prod.hasAccessToken(), isFalse);
      expect(await prod.accessToken(), isNull);
    });

    test('removing the prod session keeps the dev session', () async {
      final dev = SecureSessionStorage(environment: AppEnvironment.dev);
      await dev.persistSession(session);
      await SecureSessionStorage(environment: AppEnvironment.prod)
          .removePersistedSession();
      expect(await dev.accessToken(), session);
    });
  });

  group('a damaged store never crashes the app', () {
    test('a failed read returns null and clears the stored session', () async {
      final broken = _BrokenStorage();
      final storage = SecureSessionStorage(
        environment: AppEnvironment.prod,
        storage: broken,
      );
      expect(await storage.accessToken(), isNull);
      expect(await storage.hasAccessToken(), isFalse);
      expect(broken.deletedKeys, contains('agriconnect.supabase.session.prod'));
    });

    test('a failed write does not throw and clears the key', () async {
      final broken = _BrokenStorage();
      final storage = SecureSessionStorage(
        environment: AppEnvironment.dev,
        storage: broken,
      );
      await expectLater(storage.persistSession(session), completes);
      expect(broken.deletedKeys, contains('agriconnect.supabase.session.dev'));
    });

    test('a failing delete does not throw either', () async {
      final storage = SecureSessionStorage(
        environment: AppEnvironment.dev,
        storage: _BrokenStorage(deleteAlsoFails: true),
      );
      expect(await storage.accessToken(), isNull);
      await expectLater(storage.removePersistedSession(), completes);
      await expectLater(storage.persistSession(session), completes);
    });
  });
}

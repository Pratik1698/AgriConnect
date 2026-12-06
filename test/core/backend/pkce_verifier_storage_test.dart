import 'package:agriconnect/app/app_config.dart';
import 'package:agriconnect/core/backend/pkce_verifier_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The key Supabase uses for the verifier.
const _key = 'supabase.auth.token-code-verifier';

/// A store whose reads fail, like a damaged Android Keystore.
class _UnreadableStorage extends FlutterSecureStorage {
  final List<String> deletedKeys = [];

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw PlatformException(code: 'Exception');

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => deletedKeys.add(key);
}

void main() {
  late PkceVerifierStorage storage;

  /// Everything in the encrypted store, by full key.
  Future<Map<String, String>> stored() =>
      const FlutterSecureStorage().readAll();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    storage = PkceVerifierStorage(environment: AppEnvironment.dev);
  });

  test('stores the verifier encrypted, under an environment key', () async {
    await storage.setItem(key: _key, value: 'v1/passwordRecovery');
    expect(await storage.getItem(key: _key), 'v1/passwordRecovery');
    expect(await stored(), {
      'agriconnect.supabase.pkce.dev.$_key': 'v1/passwordRecovery',
    });

    final production = PkceVerifierStorage(environment: AppEnvironment.prod);
    expect(await production.getItem(key: _key), isNull);

    await storage.removeItem(key: _key);
    expect(await storage.getItem(key: _key), isNull);
    expect(await stored(), isEmpty);
  });

  group('undoLastWrite', () {
    test('puts back the verifier the last write replaced', () async {
      await storage.setItem(key: _key, value: 'v1');
      storage.forgetLastWrite();
      await storage.setItem(key: _key, value: 'v2');
      await storage.undoLastWrite();
      expect(await storage.getItem(key: _key), 'v1');
    });

    test('removes the verifier when there was none before', () async {
      await storage.setItem(key: _key, value: 'v1');
      await storage.undoLastWrite();
      expect(await storage.getItem(key: _key), isNull);
    });

    test('only undoes once', () async {
      await storage.setItem(key: _key, value: 'v1');
      await storage.setItem(key: _key, value: 'v2');
      await storage.undoLastWrite();
      await storage.undoLastWrite();
      expect(await storage.getItem(key: _key), 'v1');
    });

    test('does nothing after forgetLastWrite', () async {
      await storage.setItem(key: _key, value: 'v1');
      storage.forgetLastWrite();
      await storage.undoLastWrite();
      expect(await storage.getItem(key: _key), 'v1');
    });

    test('does nothing once the verifier was used (removed)', () async {
      await storage.setItem(key: _key, value: 'v1');
      await storage.removeItem(key: _key);
      await storage.undoLastWrite();
      expect(await storage.getItem(key: _key), isNull);
    });

    test('does nothing if the value was changed since', () async {
      await storage.setItem(key: _key, value: 'v1');
      storage.forgetLastWrite();
      await storage.setItem(key: _key, value: 'v2');
      await const FlutterSecureStorage().write(
        key: 'agriconnect.supabase.pkce.dev.$_key',
        value: 'v3',
      );
      await storage.undoLastWrite();
      expect(await storage.getItem(key: _key), 'v3');
    });
  });

  test('a damaged entry reads as missing and is removed', () async {
    final unreadable = _UnreadableStorage();
    final damaged = PkceVerifierStorage(
      environment: AppEnvironment.dev,
      storage: unreadable,
    );
    expect(await damaged.getItem(key: _key), isNull);
    expect(unreadable.deletedKeys, ['agriconnect.supabase.pkce.dev.$_key']);
  });

  test('the unencrypted verifier of earlier versions is removed', () async {
    SharedPreferences.setMockInitialValues({
      legacyPkceVerifierKey: 'old-verifier',
      'agriconnect.locale': 'mr',
    });
    final preferences = await SharedPreferences.getInstance();
    await removeLegacyPkceVerifier(preferences);
    expect(preferences.containsKey(legacyPkceVerifierKey), isFalse);
    expect(preferences.getString('agriconnect.locale'), 'mr');
  });
}

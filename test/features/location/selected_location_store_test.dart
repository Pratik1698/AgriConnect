import 'package:agriconnect/features/location/data/selected_location_store.dart';
import 'package:agriconnect/features/location/domain/selected_location.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store that fails like a damaged Android Keystore.
class _BrokenStorage extends FlutterSecureStorage {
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
    throw _failure();
  }
}

void main() {
  const key = SelectedLocationStore.storageKey;

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<String?> stored() => const FlutterSecureStorage().read(key: key);

  test('nothing saved -> null', () async {
    expect(await SelectedLocationStore().read(), isNull);
  });

  test('save, then restore in a new store (app restart)', () async {
    final location = SelectedLocation(districtCode: 'pune');
    expect(await SelectedLocationStore().write(location), isTrue);
    expect(await SelectedLocationStore().read(), location);
  });

  test('changing the location replaces the saved one', () async {
    final store = SelectedLocationStore();
    await store.write(SelectedLocation(districtCode: 'pune'));
    await store.write(SelectedLocation(districtCode: 'satara'));
    expect(await store.read(), SelectedLocation(districtCode: 'satara'));
  });

  test('clear removes it', () async {
    final store = SelectedLocationStore();
    await store.write(SelectedLocation(districtCode: 'pune'));
    await store.clear();
    expect(await store.read(), isNull);
    expect(await stored(), isNull);
  });

  test('stored form: versioned, only the codes', () async {
    await SelectedLocationStore().write(SelectedLocation(districtCode: 'pune'));
    expect(await stored(), '{"v":1,"district":"pune"}');
  });

  test('round-trips taluka and village codes', () {
    final location = SelectedLocation(
      districtCode: 'district-a',
      talukaCode: 'taluka-a1',
      villageCode: 'village-a1x',
    );
    expect(
      SelectedLocationStore.decode(SelectedLocationStore.encode(location)),
      location,
    );
  });

  group('damaged or outdated values are removed', () {
    for (final raw in [
      'not json',
      '[]',
      '{"district":"pune"}',
      '{"v":2,"district":"pune"}',
      '{"v":"1","district":"pune"}',
      '{"v":1}',
      '{"v":1,"district":7}',
      '{"v":1,"district":"Pune"}',
      '{"v":1,"district":"pune","village":"v1"}',
      '{"v":1,"district":"pune","taluka":5}',
    ]) {
      test(raw, () async {
        FlutterSecureStorage.setMockInitialValues({key: raw});
        expect(await SelectedLocationStore().read(), isNull);
        expect(await stored(), isNull);
      });
    }
  });

  test('a storage failure on read gives null and removes the value', () async {
    final storage = _BrokenStorage();
    expect(await SelectedLocationStore(storage: storage).read(), isNull);
    expect(storage.deletedKeys, [key]);
  });

  test('a storage failure on write is reported, not thrown', () async {
    final storage = _BrokenStorage();
    expect(
      await SelectedLocationStore(storage: storage)
          .write(SelectedLocation(districtCode: 'pune')),
      isFalse,
    );
  });

  test('a storage failure on clear is not thrown', () async {
    await SelectedLocationStore(storage: _BrokenStorage()).clear();
  });
}

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/app_config.dart';

/// Keeps the Supabase sign-in session encrypted on the phone.
///
/// Android stores it with flutter_secure_storage (keys held by the Android
/// Keystore). Each environment uses its own key, so a development session
/// can never be loaded by a production build.
///
/// A damaged store never crashes the app: the stored session is removed and
/// the user simply signs in again.
class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage({
    required AppEnvironment environment,
    this._storage = const FlutterSecureStorage(),
  }) : _key = keyFor(environment);

  /// The storage key used for [environment].
  static String keyFor(AppEnvironment environment) =>
      'agriconnect.supabase.session.${environment.name}';

  final String _key;
  final FlutterSecureStorage _storage;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async => (await _readSafely()) != null;

  @override
  Future<String?> accessToken() => _readSafely();

  @override
  Future<void> persistSession(String persistSessionString) async {
    try {
      await _storage.write(key: _key, value: persistSessionString);
    } on PlatformException {
      // The session stays in memory for this run; the user signs in again
      // after a restart.
      await _deleteSafely();
    }
  }

  @override
  Future<void> removePersistedSession() => _deleteSafely();

  Future<String?> _readSafely() async {
    try {
      return await _storage.read(key: _key);
    } on PlatformException {
      await _deleteSafely();
      return null;
    }
  }

  Future<void> _deleteSafely() async {
    try {
      await _storage.delete(key: _key);
    } on PlatformException {
      // Nothing more can be done; reads will keep returning null.
    }
  }
}

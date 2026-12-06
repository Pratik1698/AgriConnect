import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/app_config.dart';

/// Keeps the PKCE code verifier of email links encrypted on the phone.
///
/// Supabase writes a new verifier before every sign-up, resend or
/// password-reset request, and needs it again when the email link is
/// opened. Android stores it with flutter_secure_storage (keys held by the
/// Android Keystore), not in plain app settings. Each environment uses its
/// own keys.
///
/// Supabase also writes the new verifier when the request is then refused
/// (for example "too many attempts"), which would break the link in the
/// email sent earlier. [undoLastWrite] puts the earlier verifier back in
/// that case.
class PkceVerifierStorage extends GotrueAsyncStorage {
  PkceVerifierStorage({
    required AppEnvironment environment,
    this._storage = const FlutterSecureStorage(),
  }) : _prefix = keyPrefixFor(environment);

  /// The prefix of every storage key used for [environment].
  static String keyPrefixFor(AppEnvironment environment) =>
      'agriconnect.supabase.pkce.${environment.name}.';

  final String _prefix;
  final FlutterSecureStorage _storage;

  _Write? _lastWrite;

  @override
  Future<String?> getItem({required String key}) => _read(key);

  @override
  Future<void> setItem({required String key, required String value}) async {
    final previous = await _read(key);
    await _storage.write(key: _prefix + key, value: value);
    _lastWrite = _Write(key: key, previous: previous, value: value);
  }

  @override
  Future<void> removeItem({required String key}) async {
    _lastWrite = null;
    await _delete(key);
  }

  /// Forgets the most recent write, so that [undoLastWrite] only affects
  /// writes made after this call.
  void forgetLastWrite() => _lastWrite = null;

  /// Puts back the value that the most recent write replaced (or removes
  /// the entry if there was none), unless something changed it since.
  ///
  /// Call this only when the server refused the request, so that no email
  /// with the new verifier exists.
  Future<void> undoLastWrite() async {
    final write = _lastWrite;
    _lastWrite = null;
    if (write == null) return;
    if (await _read(write.key) != write.value) return;
    final previous = write.previous;
    if (previous == null) {
      await _delete(write.key);
    } else {
      await _storage.write(key: _prefix + write.key, value: previous);
    }
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: _prefix + key);
    } on PlatformException {
      // A damaged entry is removed; the email link then reports that it
      // can no longer be used, and the user asks for a new one.
      await _delete(key);
      return null;
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _storage.delete(key: _prefix + key);
    } on PlatformException {
      // Nothing more can be done; reads keep failing and return null.
    }
  }
}

class _Write {
  const _Write({
    required this.key,
    required this.previous,
    required this.value,
  });

  final String key;
  final String? previous;
  final String value;
}

/// The key under which earlier app versions (through the Supabase library
/// default) kept the verifier unencrypted in app settings.
const String legacyPkceVerifierKey = 'supabase.auth.token-code-verifier';

/// Removes the unencrypted verifier left by earlier app versions.
Future<void> removeLegacyPkceVerifier(SharedPreferences preferences) async {
  if (preferences.containsKey(legacyPkceVerifierKey)) {
    await preferences.remove(legacyPkceVerifierKey);
  }
}

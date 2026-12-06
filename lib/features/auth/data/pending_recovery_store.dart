import 'package:shared_preferences/shared_preferences.dart';

/// Remembers, across app restarts, that the signed-in user opened a
/// password-reset link but has not saved a new password yet.
///
/// Supabase stores the recovery session like any other session, so without
/// this marker a restarted app would let the user in without setting the
/// new password. Only the user id is stored, never the email or a token.
class PendingRecoveryStore {
  PendingRecoveryStore(this._preferences);

  static const String storageKey = 'agriconnect.pending_password_reset';

  final SharedPreferences _preferences;

  /// The user id with an unfinished password reset, or null.
  String? read() => _preferences.getString(storageKey);

  Future<void> save(String userId) =>
      _preferences.setString(storageKey, userId);

  Future<void> clear() => _preferences.remove(storageKey);
}

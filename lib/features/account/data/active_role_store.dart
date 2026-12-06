import 'package:shared_preferences/shared_preferences.dart';

import '../domain/account.dart';

/// Remembers which mode (farmer or provider) each user last used on this
/// phone.
///
/// This is a display preference only. It never grants anything: the saved
/// role is ignored unless the database assigns it to the user.
class ActiveRoleStore {
  ActiveRoleStore(this._preferences);

  final SharedPreferences _preferences;

  static String keyFor(String userId) => 'agriconnect.active_role.$userId';

  AppRole? read(String userId) =>
      AppRole.fromCode(_preferences.getString(keyFor(userId)));

  Future<void> write(String userId, AppRole role) =>
      _preferences.setString(keyFor(userId), role.code);
}

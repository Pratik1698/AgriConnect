import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/application/auth_providers.dart';
import '../features/auth/domain/auth_status.dart';
import 'app_routes.dart';

/// Longest accepted return path, in characters.
const int maxReturnPathLength = 200;

final RegExp _safePathCharacters = RegExp(r'^[a-z0-9/_-]+$');

/// Whether [path] may be used as the destination after login.
///
/// Only in-app browse screens below the farmer home are accepted: a plain
/// path (no scheme, host, query, fragment, `..` or `//`) of lowercase
/// letters, digits, `/`, `_` and `-`. Anything else, including the login
/// and account screens, is refused.
bool isSafeReturnPath(String? path) {
  if (path == null || path.length > maxReturnPathLength) return false;
  if (!_safePathCharacters.hasMatch(path)) return false;
  if (path.contains('//') || path.contains('..') || path.endsWith('/')) {
    return false;
  }
  return path != AppRoutes.browse && AppRoutes.isPublic(path);
}

/// The browse screen to return to after logging in, or null.
///
/// Held in memory only. Set when "Log in" is tapped on a browse screen,
/// used once by the router after onboarding, and cleared on sign-out and
/// when a password reset starts. It only picks a destination: sign-in and
/// onboarding are unchanged.
class LoginReturnController extends Notifier<String?> {
  @override
  String? build() {
    ref.listen(authStatusProvider, (_, status) {
      if (status is! SignedIn) state = null;
    });
    return null;
  }

  /// Remembers [path] if it is safe; otherwise forgets any earlier one.
  void remember(String path) => state = isSafeReturnPath(path) ? path : null;

  /// Forgets [path] once it has been used (if it is still the one held).
  void consume(String path) {
    if (state == path) state = null;
  }

  void clear() => state = null;
}

final loginReturnProvider = NotifierProvider<LoginReturnController, String?>(
  LoginReturnController.new,
);

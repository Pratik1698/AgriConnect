/// Route paths.
abstract final class AppRoutes {
  /// Only route of a build without a backend (placeholder screen).
  static const String unconfigured = '/';

  /// Shown while the signed-in user's account loads, or if loading failed.
  static const String splash = '/splash';

  static const String login = '/login';
  static const String register = '/register';
  static const String checkEmail = '/check-email';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String completeProfile = '/complete-profile';
  static const String chooseRole = '/choose-role';
  static const String home = '/home';
  static const String account = '/account';
  static const String editProfile = '/account/edit-profile';

  /// Screens for people who are not signed in.
  static const Set<String> signedOutOnly = {
    login,
    register,
    checkEmail,
    forgotPassword,
  };
}

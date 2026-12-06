import '../features/discovery/domain/service_category.dart';

/// Route paths.
abstract final class AppRoutes {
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

  /// The farmer home: the first screen for everyone who is not signed in,
  /// and for builds without a backend.
  static const String browse = '/browse';
  static const String browseLocation = '/browse/location';

  /// The service list of [category].
  static String category(ServiceCategory category) =>
      '$browse/category/${category.slug}';

  /// The details of listing [id] in [category].
  static String service(ServiceCategory category, String id) =>
      '${AppRoutes.category(category)}/service/$id';

  /// Screens for people who are not signed in.
  static const Set<String> signedOutOnly = {
    login,
    register,
    checkEmail,
    forgotPassword,
  };

  /// Whether [location] is a public browse screen, open to everyone.
  static bool isPublic(String location) =>
      location == browse || location.startsWith('$browse/');
}

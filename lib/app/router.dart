import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/account/application/account_providers.dart';
import '../features/account/domain/account.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/account/presentation/choose_role_screen.dart';
import '../features/account/presentation/home_screen.dart';
import '../features/account/presentation/profile_form_screen.dart';
import '../features/account/presentation/splash_screen.dart';
import '../features/auth/application/auth_providers.dart';
import '../features/auth/domain/auth_status.dart';
import '../features/auth/presentation/check_email_screen.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/reset_password_screen.dart';
import 'app_routes.dart';
import 'placeholder_home_screen.dart';

export 'app_routes.dart';

/// Decides where the user may be. Returns the path to send them to, or null
/// to stay at [location].
///
/// - No backend: only the placeholder screen.
/// - Password recovery: only the reset screen.
/// - Signed out: only the login, registration and password screens.
/// - Signed in: the account is loaded first (splash), then the profile form
///   until the profile is complete, then role selection until the database
///   assigns at least one role, then the app.
///
/// This only controls navigation. The database decides what each user may
/// read or change.
@visibleForTesting
String? authRedirect({
  required bool backendConfigured,
  required AuthStatus auth,
  required Account? account,
  required String location,
}) {
  String? goTo(String target) => location == target ? null : target;

  if (!backendConfigured) return goTo(AppRoutes.unconfigured);

  switch (auth) {
    case RecoveringPassword():
      return goTo(AppRoutes.resetPassword);
    case SignedOut():
      return AppRoutes.signedOutOnly.contains(location)
          ? null
          : AppRoutes.login;
    case SignedIn():
      if (account == null) return goTo(AppRoutes.splash);
      if (account.needsProfile) return goTo(AppRoutes.completeProfile);
      if (account.needsRole) return goTo(AppRoutes.chooseRole);
      const appRoutes = {
        AppRoutes.home,
        AppRoutes.account,
        AppRoutes.editProfile,
      };
      return appRoutes.contains(location) ? null : AppRoutes.home;
  }
}

/// The app's router. Redirects follow the sign-in state and the account.
final routerProvider = Provider<GoRouter>((ref) {
  final backendConfigured = ref.read(authRepositoryProvider) != null;

  // Tells the router to re-run its redirect when sign-in or account change.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStatusProvider, (_, _) => refresh.value++);
  ref.listen(currentAccountProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: backendConfigured
        ? AppRoutes.splash
        : AppRoutes.unconfigured,
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(
      backendConfigured: backendConfigured,
      auth: ref.read(authStatusProvider),
      account: ref.read(currentAccountProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.unconfigured,
        builder: (context, state) => const PlaceholderHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkEmail,
        // The email is passed in memory only, never in the URL.
        redirect: (context, state) =>
            state.extra is String ? null : AppRoutes.login,
        builder: (context, state) =>
            CheckEmailScreen(email: state.extra! as String),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => ForgotPasswordScreen(
          initialEmail: state.extra is String ? state.extra! as String : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.completeProfile,
        builder: (context, state) => const ProfileFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.chooseRole,
        builder: (context, state) => const ChooseRoleScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) => const AccountScreen(),
        routes: [
          GoRoute(
            path: 'edit-profile',
            builder: (context, state) => const ProfileFormScreen(editing: true),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

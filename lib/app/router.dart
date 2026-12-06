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
import '../features/discovery/domain/service_category.dart';
import '../features/discovery/presentation/farmer_home_screen.dart';
import '../features/discovery/presentation/service_details_screen.dart';
import '../features/discovery/presentation/service_list_screen.dart';
import '../features/location/presentation/location_picker_screen.dart';
import 'app_routes.dart';
import 'login_return.dart';

export 'app_routes.dart';

/// Decides where the user may be. Returns the path to send them to, or null
/// to stay at [location].
///
/// - The public browse screens (`/browse...`) are open to everyone, except
///   during a password reset.
/// - No backend: only the browse screens.
/// - Password recovery: only the reset screen (checked first).
/// - Signed out: the browse screens and the login, registration and
///   password screens. After a finished password reset, the login screen;
///   anything else goes to the farmer home.
/// - Signed in: the account is loaded first (splash), then the profile form
///   until the profile is complete, then role selection until the database
///   assigns at least one role, then the app. A safe [returnTo] path (the
///   browse screen where "Log in" was tapped) replaces the home screen as
///   the destination once onboarding is done.
///
/// This only controls navigation. The database decides what each user may
/// read or change.
@visibleForTesting
String? authRedirect({
  required bool backendConfigured,
  required AuthStatus auth,
  required Account? account,
  required String location,
  String? returnTo,
}) {
  String? goTo(String target) => location == target ? null : target;
  final public = AppRoutes.isPublic(location);

  if (!backendConfigured) return public ? null : AppRoutes.browse;

  switch (auth) {
    case RecoveringPassword():
      return goTo(AppRoutes.resetPassword);
    case SignedOut():
      if (public || AppRoutes.signedOutOnly.contains(location)) return null;
      // A finished password reset: log in again with the new password.
      if (location == AppRoutes.resetPassword) return AppRoutes.login;
      return AppRoutes.browse;
    case SignedIn():
      if (account == null) return goTo(AppRoutes.splash);
      if (account.needsProfile) return goTo(AppRoutes.completeProfile);
      if (account.needsRole) return goTo(AppRoutes.chooseRole);
      const appRoutes = {
        AppRoutes.home,
        AppRoutes.account,
        AppRoutes.editProfile,
      };
      if (public || appRoutes.contains(location)) return null;
      return isSafeReturnPath(returnTo) ? returnTo : AppRoutes.home;
  }
}

/// After sign-out (or an expired session), leaves an account screen that
/// was opened on top of a public browse screen.
///
/// The redirect only sees the bottom screen of the stack. When that is a
/// public browse screen, it allows it, so an account screen pushed on top
/// (Account, Edit profile) would stay open without an account. This looks
/// at the top screen instead and goes to the farmer home.
///
/// Does nothing when the top screen is public or for signed-out users, and
/// when the bottom screen is not public: the redirect already replaces that
/// whole stack, so navigating here too would navigate twice.
@visibleForTesting
void leaveProtectedScreenAfterSignOut(GoRouter router) {
  final stack = router.routerDelegate.currentConfiguration;
  if (stack.isEmpty) return;
  final top = stack.last.matchedLocation;
  if (AppRoutes.isPublic(top) || AppRoutes.signedOutOnly.contains(top)) {
    return;
  }
  final bottom = stack.matches
      .lastWhere((match) => match is! ImperativeRouteMatch)
      .matchedLocation;
  if (!AppRoutes.isPublic(bottom)) return;
  router.go(AppRoutes.browse);
}

/// The app's router. Redirects follow the sign-in state and the account.
final routerProvider = Provider<GoRouter>((ref) {
  final backendConfigured = ref.read(authRepositoryProvider) != null;

  late final GoRouter router;

  // Tells the router to re-run its redirect when sign-in or account change.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStatusProvider, (_, status) {
    refresh.value++;
    if (status is SignedOut) leaveProtectedScreenAfterSignOut(router);
  });
  ref.listen(currentAccountProvider, (_, _) => refresh.value++);

  router = GoRouter(
    initialLocation: backendConfigured ? AppRoutes.splash : AppRoutes.browse,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStatusProvider);
      final returnTo = ref.read(loginReturnProvider);
      final target = authRedirect(
        backendConfigured: backendConfigured,
        auth: auth,
        account: ref.read(currentAccountProvider),
        location: state.matchedLocation,
        returnTo: returnTo,
      );
      // The return path is used once. Cleared after the redirect, because
      // providers must not change while the router is redirecting.
      if (returnTo != null && target == returnTo) {
        Future.microtask(
          () => ref.read(loginReturnProvider.notifier).consume(returnTo),
        );
      }
      return target;
    },
    routes: [
      GoRoute(
        path: AppRoutes.browse,
        builder: (context, state) => const FarmerHomeScreen(),
        routes: [
          GoRoute(
            path: 'location',
            builder: (context, state) => const LocationPickerScreen(),
          ),
          GoRoute(
            path: 'category/:category',
            redirect: (context, state) =>
                ServiceCategory.fromSlug(state.pathParameters['category']) ==
                    null
                ? AppRoutes.browse
                : null,
            builder: (context, state) => ServiceListScreen(
              category: ServiceCategory.fromSlug(
                state.pathParameters['category'],
              )!,
            ),
            routes: [
              GoRoute(
                path: 'service/:id',
                builder: (context, state) => ServiceDetailsScreen(
                  category: ServiceCategory.fromSlug(
                    state.pathParameters['category'],
                  )!,
                  listingId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
        ],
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

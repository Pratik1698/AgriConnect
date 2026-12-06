import 'package:agriconnect/app/router.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';

const _signedIn = SignedIn(userId: 'u1');
const _complete = UserProfile(
  id: 'u1',
  displayName: 'Ramesh',
  district: District.sangli,
  preferredLanguage: AppLanguage.mr,
);
const _ready = Account(profile: _complete, roles: {AppRole.farmer});

String? _redirect(
  String location, {
  AuthStatus auth = const SignedOut(),
  Account? account,
  bool configured = true,
}) {
  return authRedirect(
    backendConfigured: configured,
    auth: auth,
    account: account,
    location: location,
  );
}

void main() {
  const allRoutes = [
    AppRoutes.unconfigured,
    AppRoutes.splash,
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.checkEmail,
    AppRoutes.forgotPassword,
    AppRoutes.resetPassword,
    AppRoutes.completeProfile,
    AppRoutes.chooseRole,
    AppRoutes.home,
    AppRoutes.account,
    AppRoutes.editProfile,
  ];

  /// Where the user ends up when trying to open [location].
  String landing(String location, {AuthStatus? auth, Account? account}) {
    final target = _redirect(
      location,
      auth: auth ?? const SignedOut(),
      account: account,
    );
    return target ?? location;
  }

  test('no backend: only the placeholder screen', () {
    for (final route in allRoutes) {
      expect(
        _redirect(route, configured: false, auth: _signedIn, account: _ready) ??
            route,
        AppRoutes.unconfigured,
        reason: route,
      );
    }
  });

  group('signed out', () {
    test('may open only login, register, check-email and forgot-password', () {
      for (final route in allRoutes) {
        final allowed = AppRoutes.signedOutOnly.contains(route);
        expect(
          landing(route),
          allowed ? route : AppRoutes.login,
          reason: route,
        );
      }
    });
  });

  group('signed in', () {
    test('waits on the splash screen until the account is loaded', () {
      for (final route in allRoutes) {
        expect(
          landing(route, auth: _signedIn),
          AppRoutes.splash,
          reason: route,
        );
      }
    });

    test('incomplete profile -> profile form, whatever is requested', () {
      const account = Account(
        profile: UserProfile(id: 'u1'),
        roles: {},
      );
      for (final route in allRoutes) {
        expect(
          landing(route, auth: _signedIn, account: account),
          AppRoutes.completeProfile,
          reason: route,
        );
      }
    });

    test('no role yet -> role selection', () {
      const account = Account(profile: _complete, roles: {});
      for (final route in allRoutes) {
        expect(
          landing(route, auth: _signedIn, account: account),
          AppRoutes.chooseRole,
          reason: route,
        );
      }
    });

    test('ready: app screens open, everything else goes home', () {
      const appScreens = {
        AppRoutes.home,
        AppRoutes.account,
        AppRoutes.editProfile,
      };
      for (final route in allRoutes) {
        expect(
          landing(route, auth: _signedIn, account: _ready),
          appScreens.contains(route) ? route : AppRoutes.home,
          reason: route,
        );
      }
    });
  });

  test('password recovery: only the reset screen', () {
    const recovering = RecoveringPassword(userId: 'u1');
    for (final route in allRoutes) {
      expect(
        landing(route, auth: recovering, account: _ready),
        AppRoutes.resetPassword,
        reason: route,
      );
    }
  });
}

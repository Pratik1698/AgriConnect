import 'package:agriconnect/app/router.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:agriconnect/features/discovery/domain/service_category.dart';
import 'package:flutter_test/flutter_test.dart';

const _signedIn = SignedIn(userId: 'u1');
const _complete = UserProfile(
  id: 'u1',
  displayName: 'Ramesh',
  district: District.sangli,
  preferredLanguage: AppLanguage.mr,
);
const _ready = Account(profile: _complete, roles: {AppRole.farmer});
const _provider = Account(profile: _complete, roles: {AppRole.serviceProvider});

String? _redirect(
  String location, {
  AuthStatus auth = const SignedOut(),
  Account? account,
  bool configured = true,
  String? returnTo,
}) {
  return authRedirect(
    backendConfigured: configured,
    auth: auth,
    account: account,
    location: location,
    returnTo: returnTo,
  );
}

void main() {
  final detailsPath = AppRoutes.service(
    ServiceCategory.droneSpraying,
    'demo-drone-spraying-1',
  );
  final publicRoutes = [
    AppRoutes.browse,
    AppRoutes.browseLocation,
    for (final category in ServiceCategory.values) AppRoutes.category(category),
    detailsPath,
  ];
  const accountRoutes = [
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
  final allRoutes = [...publicRoutes, ...accountRoutes];

  /// Where the user ends up when trying to open [location].
  String landing(
    String location, {
    AuthStatus? auth,
    Account? account,
    String? returnTo,
  }) {
    final target = _redirect(
      location,
      auth: auth ?? const SignedOut(),
      account: account,
      returnTo: returnTo,
    );
    return target ?? location;
  }

  test('route paths', () {
    expect(
      AppRoutes.category(ServiceCategory.machineryRental),
      '/browse/category/machinery-rental',
    );
    expect(
      detailsPath,
      '/browse/category/drone-spraying/service/demo-drone-spraying-1',
    );
    for (final route in publicRoutes) {
      expect(AppRoutes.isPublic(route), isTrue, reason: route);
    }
    for (final route in [...accountRoutes, '/browser', '/', '/browsex/a']) {
      expect(AppRoutes.isPublic(route), isFalse, reason: route);
    }
  });

  test('no backend: only the browse screens', () {
    for (final route in allRoutes) {
      expect(
        _redirect(route, configured: false, auth: _signedIn, account: _ready) ??
            route,
        AppRoutes.isPublic(route) ? route : AppRoutes.browse,
        reason: route,
      );
    }
  });

  group('signed out', () {
    test('may browse, and open login, register, check-email and '
        'forgot-password', () {
      for (final route in allRoutes) {
        final allowed =
            AppRoutes.isPublic(route) ||
            AppRoutes.signedOutOnly.contains(route);
        if (allowed) expect(landing(route), route, reason: route);
      }
    });

    test('account screens go to the farmer home', () {
      for (final route in [
        AppRoutes.splash,
        AppRoutes.completeProfile,
        AppRoutes.chooseRole,
        AppRoutes.home,
        AppRoutes.account,
        AppRoutes.editProfile,
      ]) {
        expect(landing(route), AppRoutes.browse, reason: route);
      }
    });

    test('after a finished password reset: the login screen', () {
      expect(landing(AppRoutes.resetPassword), AppRoutes.login);
    });

    test('a return path changes nothing while signed out', () {
      expect(landing(AppRoutes.home, returnTo: detailsPath), AppRoutes.browse);
    });
  });

  group('signed in', () {
    test('waits on the splash screen until the account is loaded', () {
      for (final route in allRoutes) {
        expect(
          landing(route, auth: _signedIn, returnTo: detailsPath),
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
          landing(
            route,
            auth: _signedIn,
            account: account,
            returnTo: detailsPath,
          ),
          AppRoutes.completeProfile,
          reason: route,
        );
      }
    });

    test('no role yet -> role selection', () {
      const account = Account(profile: _complete, roles: {});
      for (final route in allRoutes) {
        expect(
          landing(
            route,
            auth: _signedIn,
            account: account,
            returnTo: detailsPath,
          ),
          AppRoutes.chooseRole,
          reason: route,
        );
      }
    });

    test('ready: app and browse screens open, everything else goes home', () {
      const appScreens = {
        AppRoutes.home,
        AppRoutes.account,
        AppRoutes.editProfile,
      };
      for (final account in [_ready, _provider]) {
        for (final route in allRoutes) {
          final allowed =
              appScreens.contains(route) || AppRoutes.isPublic(route);
          expect(
            landing(route, auth: _signedIn, account: account),
            allowed ? route : AppRoutes.home,
            reason: route,
          );
        }
      }
    });

    test('ready: after onboarding, returns to the browse screen where '
        '"Log in" was tapped', () {
      for (final route in [
        AppRoutes.login,
        AppRoutes.splash,
        AppRoutes.completeProfile,
        AppRoutes.chooseRole,
      ]) {
        expect(
          landing(
            route,
            auth: _signedIn,
            account: _ready,
            returnTo: detailsPath,
          ),
          detailsPath,
          reason: route,
        );
      }
    });

    test('ready: an unsafe return path is ignored', () {
      for (final unsafe in [
        AppRoutes.account,
        AppRoutes.resetPassword,
        AppRoutes.browse,
        'https://example.com/browse/x',
        '//example.com',
        '/browse/../account',
        '/browse/category/x?next=/account',
        '',
      ]) {
        expect(
          landing(
            AppRoutes.login,
            auth: _signedIn,
            account: _ready,
            returnTo: unsafe,
          ),
          AppRoutes.home,
          reason: unsafe,
        );
      }
    });
  });

  test('password recovery: only the reset screen, browse screens included', () {
    const recovering = RecoveringPassword(userId: 'u1');
    for (final route in allRoutes) {
      expect(
        landing(
          route,
          auth: recovering,
          account: _ready,
          returnTo: detailsPath,
        ),
        AppRoutes.resetPassword,
        reason: route,
      );
    }
  });
}

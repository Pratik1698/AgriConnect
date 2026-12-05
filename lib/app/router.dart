import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'placeholder_home_screen.dart';

/// Route paths. Phase 1 adds onboarding, login and the farmer/provider shells.
abstract final class AppRoutes {
  static const String home = '/';
}

/// The app's router, provided through Riverpod so later phases can make
/// redirects depend on login and mode state.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const PlaceholderHomeScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/login_return.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/auth_status.dart';

/// App-bar "Log in" button on the browse screens, for people who are not
/// signed in. Remembers the current screen, so the router can return there
/// after login and onboarding.
///
/// The login screen is opened with `go`, not `push`: the router's sign-in
/// redirects only see the bottom screen of a pushed stack, so a pushed
/// login screen would stay open after signing in.
///
/// Hidden when signed in, and in builds without a backend (no login).
class LoginAction extends ConsumerWidget {
  const LoginAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasBackend = ref.watch(authRepositoryProvider) != null;
    final signedOut = ref.watch(authStatusProvider) is SignedOut;
    if (!hasBackend || !signedOut) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return TextButton.icon(
      onPressed: () {
        ref
            .read(loginReturnProvider.notifier)
            .remember(GoRouterState.of(context).uri.path);
        context.go(AppRoutes.login);
      },
      icon: const Icon(Icons.login_rounded),
      label: Text(l10n.browseLogInButton),
    );
  }
}

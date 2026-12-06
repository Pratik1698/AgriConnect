import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/widgets/language_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/domain/auth_status.dart';
import 'farmer_home_view.dart';
import 'widgets/login_action.dart';

/// The public farmer home (`/browse`): the first screen for anyone who is
/// not signed in. Browsing never requires login.
class FarmerHomeScreen extends ConsumerWidget {
  const FarmerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final signedIn = ref.watch(authStatusProvider) is SignedIn;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          const LanguageButton(),
          if (signedIn) ...[
            IconButton(
              tooltip: l10n.browseMyHome,
              icon: const Icon(Icons.home_outlined),
              onPressed: () => context.go(AppRoutes.home),
            ),
            IconButton(
              tooltip: l10n.accountTitle,
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => context.push(AppRoutes.account),
            ),
          ] else
            const LoginAction(),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: const FarmerHomeView(),
            ),
          ),
        ),
      ),
    );
  }
}

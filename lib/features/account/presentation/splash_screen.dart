import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/sign_out_action.dart';
import '../application/account_providers.dart';

/// Shown while the signed-in user's account loads. If loading fails, offers
/// Retry and Log out, so the user is never stuck.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final account = ref.watch(accountProvider);
    final error = account.hasError && !account.isLoading ? account.error : null;
    return Scaffold(
      body: SafeArea(
        child: error == null
            ? const LoadingView()
            : Column(
                children: [
                  Expanded(
                    child: ErrorView(
                      error: error,
                      onRetry: () =>
                          ref.read(accountProvider.notifier).reload(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextButton.icon(
                      onPressed: () => signOutWithFeedback(context, ref),
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(l10n.signOutButton),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

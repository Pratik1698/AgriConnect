import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../l10n/app_localizations.dart';
import '../application/account_providers.dart';
import '../domain/account.dart';
import 'account_labels.dart';

/// Home screen for the active mode. Farmer and provider features are added
/// in later phases; for now it shows which mode is active.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _switchMode(
    BuildContext context,
    WidgetRef ref,
    AppRole next,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    await ref.read(activeRoleProvider.notifier).select(next);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.switchedToMode(modeName(l10n, next)))),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final account = ref.watch(currentAccountProvider);
    final role = ref.watch(activeRoleProvider);
    if (account == null || role == null) {
      return const Scaffold(body: LoadingView());
    }
    final otherRoles = account.roles.where((r) => r != role).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(modeName(l10n, role)),
        actions: [
          const LanguageButton(),
          IconButton(
            tooltip: l10n.accountTitle,
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push(AppRoutes.account),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  roleIcon(role),
                  size: 72,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.homeWelcome(account.profile.displayName ?? ''),
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  role == AppRole.farmer
                      ? l10n.homeFarmerComingSoon
                      : l10n.homeProviderComingSoon,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                if (otherRoles.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    onPressed: () =>
                        _switchMode(context, ref, otherRoles.first),
                    icon: Icon(roleIcon(otherRoles.first)),
                    label: Text(
                      l10n.switchModeButton(modeName(l10n, otherRoles.first)),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

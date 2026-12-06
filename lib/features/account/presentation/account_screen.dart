import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/domain/auth_status.dart';
import '../../auth/presentation/sign_out_action.dart';
import '../application/account_providers.dart';
import '../domain/account.dart';
import 'account_labels.dart';

/// Account details: profile, roles, active mode and log out.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _busy = false;

  Future<void> _addRole(AppRole role) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(accountProvider.notifier).addRoles({role});
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.accountRoleAdded(roleName(l10n, role)))),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(errorMessage(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _busy = true);
    await signOutWithFeedback(context, ref);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final account = ref.watch(currentAccountProvider);
    final activeRole = ref.watch(activeRoleProvider);
    final auth = ref.watch(authStatusProvider);
    final email = auth is SignedIn ? auth.email : null;

    if (account == null) {
      return const Scaffold(body: LoadingView());
    }
    final missingRoles = AppRole.values
        .where((role) => !account.roles.contains(role))
        .toList();
    final assignedRoles = AppRole.values.where(account.roles.contains).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            ListTile(
              leading: const Icon(Icons.person_rounded, size: 36),
              title: Text(
                account.profile.displayName ?? '',
                style: theme.textTheme.titleLarge,
              ),
              subtitle: Text(
                [
                  ?email,
                  if (account.profile.district case final district?)
                    districtName(l10n, district),
                ].join('\n'),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.accountEditProfile),
              trailing: const Icon(Icons.chevron_right_rounded),
              enabled: !_busy,
              onTap: () => context.push(AppRoutes.editProfile),
            ),
            const Divider(),
            _SectionTitle(l10n.accountRolesTitle),
            for (final role in assignedRoles)
              ListTile(
                leading: Icon(roleIcon(role)),
                title: Text(roleName(l10n, role)),
                trailing: Icon(
                  Icons.check_circle_rounded,
                  color: theme.colorScheme.primary,
                ),
              ),
            for (final role in missingRoles)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: _busy ? null : () => _addRole(role),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    l10n.accountAddRole(roleName(l10n, role)),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            if (assignedRoles.length > 1) ...[
              const Divider(),
              _SectionTitle(l10n.accountActiveMode),
              RadioGroup<AppRole>(
                groupValue: activeRole,
                onChanged: (role) {
                  if (role != null && !_busy) {
                    ref.read(activeRoleProvider.notifier).select(role);
                  }
                },
                child: Column(
                  children: [
                    for (final role in assignedRoles)
                      RadioListTile<AppRole>(
                        value: role,
                        secondary: Icon(roleIcon(role)),
                        title: Text(modeName(l10n, role)),
                      ),
                  ],
                ),
              ),
            ],
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _busy ? null : _signOut,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }
}

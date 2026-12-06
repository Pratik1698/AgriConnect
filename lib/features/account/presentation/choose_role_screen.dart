import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/form_message.dart';
import '../../../core/widgets/language_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/account_providers.dart';
import '../domain/account.dart';
import 'account_labels.dart';

/// Lets a new user pick farmer, service provider or both.
class ChooseRoleScreen extends ConsumerStatefulWidget {
  const ChooseRoleScreen({super.key});

  @override
  ConsumerState<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends ConsumerState<ChooseRoleScreen> {
  final Set<AppRole> _selected = {};
  bool _busy = false;
  bool _showRequired = false;
  Object? _error;

  Future<void> _continue() async {
    if (_busy) return;
    if (_selected.isEmpty) {
      setState(() => _showRequired = true);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // On success the router opens the home screen.
      await ref.read(accountProvider.notifier).addRoles({..._selected});
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = _error;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chooseRoleTitle),
        automaticallyImplyLeading: false,
        actions: const [LanguageButton()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.chooseRoleIntro, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 16),
              for (final role in AppRole.values) ...[
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: CheckboxListTile(
                    value: _selected.contains(role),
                    onChanged: _busy
                        ? null
                        : (checked) => setState(() {
                            _showRequired = false;
                            if (checked ?? false) {
                              _selected.add(role);
                            } else {
                              _selected.remove(role);
                            }
                          }),
                    secondary: Icon(roleIcon(role), size: 36),
                    title: Text(
                      roleName(l10n, role),
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(roleDescription(l10n, role)),
                    isThreeLine: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (_showRequired) FormMessage.error(l10n.validationRoleRequired),
              if (error != null) FormMessage.error(errorMessage(l10n, error)),
              const SizedBox(height: 16),
              BusyButton(
                label: l10n.chooseRoleButton,
                icon: Icons.arrow_forward_rounded,
                busy: _busy,
                onPressed: _continue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

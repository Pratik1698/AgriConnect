import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/widgets/form_message.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_providers.dart';
import 'widgets/auth_form_layout.dart';

/// Shown after registration when the email address must be confirmed.
class CheckEmailScreen extends ConsumerStatefulWidget {
  const CheckEmailScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends ConsumerState<CheckEmailScreen> {
  bool _busy = false;
  bool _resent = false;
  Object? _error;

  Future<void> _resend() async {
    if (_busy || _resent) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider)!.resendConfirmation(widget.email);
      if (mounted) setState(() => _resent = true);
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
    return AuthFormLayout(
      title: l10n.checkEmailTitle,
      showBackButton: false,
      children: [
        Icon(
          Icons.mark_email_unread_outlined,
          size: 64,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.checkEmailBody(widget.email),
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        if (_resent) FormMessage.success(l10n.checkEmailResent),
        if (error != null) FormMessage.error(errorMessage(l10n, error)),
        const SizedBox(height: 8),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => context.go(AppRoutes.login),
          icon: const Icon(Icons.login_rounded),
          label: Text(l10n.backToLogin, textAlign: TextAlign.center),
        ),
        // Hidden after a successful resend: each new email replaces the
        // link of the previous one, and Supabase allows only a few emails.
        if (!_resent) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _busy ? null : _resend,
            icon: const Icon(Icons.forward_to_inbox_rounded),
            label: Text(l10n.checkEmailResend, textAlign: TextAlign.center),
          ),
        ],
      ],
    );
  }
}

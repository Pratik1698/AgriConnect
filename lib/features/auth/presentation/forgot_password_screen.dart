import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/form_message.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_providers.dart';
import '../domain/auth_validators.dart';
import 'widgets/auth_fields.dart';
import 'widgets/auth_form_layout.dart';
import '../../../core/widgets/revalidate_on_locale_change.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen>
    with RevalidateOnLocaleChange<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  GlobalKey<FormState> get formKey => _formKey;
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _busy = false;
  Object? _error;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    markSubmitted();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider)!.sendPasswordReset(_email.text);
      if (mounted) setState(() => _sentTo = normalizeEmail(_email.text));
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
    final sentTo = _sentTo;
    return AuthFormLayout(
      title: l10n.forgotTitle,
      children: [
        Icon(
          Icons.lock_reset_rounded,
          size: 56,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        if (sentTo == null) ...[
          Text(l10n.forgotBody, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: EmailField(controller: _email, enabled: !_busy),
          ),
          if (error != null) FormMessage.error(errorMessage(l10n, error)),
          const SizedBox(height: 16),
          BusyButton(
            label: l10n.forgotButton,
            icon: Icons.send_rounded,
            busy: _busy,
            onPressed: _send,
          ),
        ] else
          FormMessage.success(l10n.forgotSent(sentTo)),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(AppRoutes.login),
          child: Text(l10n.backToLogin, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

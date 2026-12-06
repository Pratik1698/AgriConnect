import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/form_message.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_providers.dart';
import '../domain/auth_validators.dart';
import 'auth_messages.dart';
import 'widgets/auth_fields.dart';
import 'widgets/auth_form_layout.dart';
import '../../../core/widgets/revalidate_on_locale_change.dart';

/// Opened from the password-reset email. The user must set a new password
/// (or log out) before using the app.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen>
    with RevalidateOnLocaleChange<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  GlobalKey<FormState> get formKey => _formKey;
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    markSubmitted();
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authStatusProvider.notifier)
          .completePasswordReset(_password.text);
      messenger.showSnackBar(SnackBar(content: Text(l10n.resetSuccess)));
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _busy = true);
    try {
      await ref.read(authStatusProvider.notifier).signOut();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = _error;
    return AuthFormLayout(
      title: l10n.resetTitle,
      showBackButton: false,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PasswordField(
                controller: _password,
                label: l10n.resetNewPasswordLabel,
                helperText: l10n.authPasswordRules,
                isNewPassword: true,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    authIssueMessage(l10n, validateNewPassword(value)),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _confirm,
                label: l10n.authConfirmPasswordLabel,
                isNewPassword: true,
                enabled: !_busy,
                onSubmitted: _save,
                validator: (value) => authIssueMessage(
                  l10n,
                  validatePasswordConfirmation(_password.text, value),
                ),
              ),
            ],
          ),
        ),
        if (error != null) FormMessage.error(errorMessage(l10n, error)),
        const SizedBox(height: 16),
        BusyButton(
          label: l10n.resetButton,
          icon: Icons.save_rounded,
          busy: _busy,
          onPressed: _save,
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _busy ? null : _signOut,
          icon: const Icon(Icons.logout_rounded),
          label: Text(l10n.signOutButton),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/form_message.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_providers.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_validators.dart';
import 'auth_messages.dart';
import 'widgets/auth_fields.dart';
import 'widgets/auth_form_layout.dart';
import '../../../core/widgets/revalidate_on_locale_change.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with RevalidateOnLocaleChange<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  GlobalKey<FormState> get formKey => _formKey;
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_busy) return;
    markSubmitted();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(authRepositoryProvider)!
          .signUp(email: _email.text, password: _password.text);
      // signedIn: the router moves on to the profile form by itself.
      if (result == SignUpResult.confirmationRequired && mounted) {
        TextInput.finishAutofillContext();
        context.go(AppRoutes.checkEmail, extra: normalizeEmail(_email.text));
      }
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
      title: l10n.registerTitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmailField(controller: _email, enabled: !_busy),
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: l10n.authPasswordLabel,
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
                onSubmitted: _register,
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
          label: l10n.registerButton,
          icon: Icons.person_add_alt_1_rounded,
          busy: _busy,
          onPressed: _register,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : () => context.go(AppRoutes.login),
          child: Text(l10n.registerHaveAccount, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../app/login_return.dart';
import '../../../core/errors/app_exception.dart';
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

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with RevalidateOnLocaleChange<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  GlobalKey<FormState> get formKey => _formKey;
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  Object? _error;
  bool _confirmationResent = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy) return;
    markSubmitted();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _confirmationResent = false;
    });
    try {
      // On success the router leaves this screen.
      await ref
          .read(authRepositoryProvider)!
          .signIn(email: _email.text, password: _password.text);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendConfirmation() async {
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider)!.resendConfirmation(_email.text);
      if (mounted) {
        setState(() {
          _error = null;
          _confirmationResent = true;
        });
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
    final needsConfirmation =
        error is AuthFailureException &&
        error.reason == AuthFailureReason.emailNotConfirmed;

    // Back (system button or "Continue without logging in") returns to the
    // browse screen where "Log in" was tapped, or to the farmer home.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _continueBrowsing();
      },
      child: AuthFormLayout(
        title: l10n.loginTitle,
        showBackButton: false,
        children: [
          Icon(
            Icons.agriculture_rounded,
            size: 56,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.appTitle,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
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
                  enabled: !_busy,
                  onSubmitted: _signIn,
                  validator: (value) =>
                      authIssueMessage(l10n, validateExistingPassword(value)),
                ),
              ],
            ),
          ),
          if (error != null) FormMessage.error(errorMessage(l10n, error)),
          if (_confirmationResent) FormMessage.success(l10n.checkEmailResent),
          if (needsConfirmation)
            TextButton.icon(
              onPressed: _busy ? null : _resendConfirmation,
              icon: const Icon(Icons.forward_to_inbox_rounded),
              label: Text(l10n.checkEmailResend),
            ),
          const SizedBox(height: 16),
          BusyButton(
            label: l10n.loginButton,
            icon: Icons.login_rounded,
            busy: _busy,
            onPressed: _signIn,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy
                ? null
                : () => context.push(
                    AppRoutes.forgotPassword,
                    extra: _email.text,
                  ),
            child: Text(l10n.loginForgotPassword, textAlign: TextAlign.center),
          ),
          const Divider(height: 32),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _busy ? null : () => context.push(AppRoutes.register),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: Text(l10n.loginCreateAccount, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 8),
          // Login is optional: browsing works without an account.
          TextButton.icon(
            onPressed: _busy ? null : _continueBrowsing,
            icon: const Icon(Icons.storefront_outlined),
            label: Text(
              l10n.loginContinueBrowsing,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  void _continueBrowsing() {
    final returnTo = ref.read(loginReturnProvider);
    ref.read(loginReturnProvider.notifier).clear();
    context.go(isSafeReturnPath(returnTo) ? returnTo! : AppRoutes.browse);
  }
}

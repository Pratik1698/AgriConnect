import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_providers.dart';

/// Signs out and, if that fails, shows why. On success the router opens the
/// login screen.
Future<void> signOutWithFeedback(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  try {
    await ref.read(authStatusProvider.notifier).signOut();
  } catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(errorMessage(l10n, error))));
  }
}

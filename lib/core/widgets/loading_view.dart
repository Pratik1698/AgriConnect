import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Standard loading state: a centred progress indicator.
///
/// Deliberately simple (no shimmer animations) for low-end phones.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Semantics(
        label: l10n.commonLoading,
        child: const CircularProgressIndicator(),
      ),
    );
  }
}

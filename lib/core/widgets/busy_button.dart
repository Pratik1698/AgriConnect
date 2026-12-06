import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// A full-width primary button that shows a spinner and ignores taps while
/// [busy], so a slow network cannot cause double submissions.
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.icon,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      onPressed: busy ? null : onPressed,
      icon: busy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: AppLocalizations.of(context).commonLoading,
              ),
            )
          : Icon(icon),
      label: Text(label, textAlign: TextAlign.center),
    );
  }
}

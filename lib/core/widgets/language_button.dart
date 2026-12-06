import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/locale_controller.dart';
import '../../l10n/app_localizations.dart';

/// App-bar button for switching between English and Marathi.
///
/// Each language is listed in its own script so users can find theirs.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.translate_rounded),
      tooltip: l10n.languageSwitchTooltip,
      initialValue: current,
      onSelected: (code) =>
          ref.read(localeControllerProvider.notifier).setLanguage(code),
      itemBuilder: (context) => [
        for (final (code, label) in [
          ('en', l10n.languageEnglish),
          ('mr', l10n.languageMarathi),
        ])
          CheckedPopupMenuItem<String>(
            value: code,
            checked: code == current,
            child: Text(label),
          ),
      ],
    );
  }
}

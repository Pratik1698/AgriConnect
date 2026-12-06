import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/preferences.dart';

/// The language the user picked inside the app, or null to follow the phone.
///
/// Saved on the phone, so the choice also applies on the login screen before
/// anyone signs in.
class LocaleController extends Notifier<Locale?> {
  static const String storageKey = 'agriconnect.locale';
  static const List<String> _supported = ['en', 'mr'];

  @override
  Locale? build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(storageKey);
    return _supported.contains(saved) ? Locale(saved!) : null;
  }

  /// Switches the app to [languageCode] (`en` or `mr`) and remembers it.
  Future<void> setLanguage(String languageCode) async {
    if (!_supported.contains(languageCode)) {
      throw ArgumentError.value(languageCode, 'languageCode');
    }
    state = Locale(languageCode);
    await ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, languageCode);
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

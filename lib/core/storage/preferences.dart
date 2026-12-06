import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Plain (unencrypted) on-device settings, such as the chosen language.
///
/// Never store secrets or personal data here: the sign-in session lives in
/// encrypted storage instead. Loaded once in `main` and provided through an
/// override, so reads are synchronous.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden at startup',
  ),
);

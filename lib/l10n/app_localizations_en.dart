// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AgriConnect';

  @override
  String get appTagline => 'Agricultural services near you';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get errorNoConnection =>
      'No internet connection. Check mobile data or Wi-Fi and try again.';

  @override
  String get errorTimeout =>
      'The server is taking too long to respond. Please try again.';

  @override
  String get errorServer =>
      'Something went wrong on our side. Please try again later.';

  @override
  String get errorUnauthorized => 'Please log in again.';

  @override
  String get errorNotFound => 'This information is no longer available.';

  @override
  String get errorValidation => 'Please check the details you entered.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get emptyDefault => 'Nothing to show yet.';

  @override
  String get offlineBanner =>
      'You are offline. Some features will not work until you reconnect.';
}

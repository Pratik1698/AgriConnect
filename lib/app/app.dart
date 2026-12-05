import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

/// Turns off Riverpod's automatic retry of failed providers.
///
/// Riverpod 3 retries failed providers by default (up to 10 times with
/// backoff). AgriConnect wants predictable behaviour instead: the user taps
/// Retry, repositories decide on read retries, and writes never retry
/// automatically. Returning `null` means "do not retry".
Duration? disableAutomaticRetry(int retryCount, Object error) => null;

/// The root widget with app-wide Riverpod configuration.
Widget buildAppRoot() {
  return const ProviderScope(
    retry: disableAutomaticRetry,
    child: AgriConnectApp(),
  );
}

/// Picks the UI language from the phone's preferred languages.
///
/// English phone -> English. Any other language -> Marathi.
/// Phase 1 adds the user's own saved choice.
Locale resolveAppLocale(List<Locale>? deviceLocales, Iterable<Locale> _) {
  final first = deviceLocales == null || deviceLocales.isEmpty
      ? null
      : deviceLocales.first;
  if (first?.languageCode == 'en') return const Locale('en');
  return const Locale('mr');
}

class AgriConnectApp extends ConsumerWidget {
  const AgriConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildAppTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveAppLocale,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

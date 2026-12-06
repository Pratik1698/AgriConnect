import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/backend/supabase_providers.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_messages.dart';
import '../core/storage/preferences.dart';
import '../features/account/application/account_providers.dart';
import '../features/account/domain/account.dart';
import '../features/auth/application/auth_providers.dart';
import '../l10n/app_localizations.dart';
import 'locale_controller.dart';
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
///
/// [supabaseClient] is null when the build has no backend. [overrides] lets
/// tests replace repositories.
Widget buildAppRoot({
  required SharedPreferences preferences,
  SupabaseClient? supabaseClient,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    retry: disableAutomaticRetry,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      supabaseClientProvider.overrideWithValue(supabaseClient),
      ...overrides,
    ],
    child: const AgriConnectApp(),
  );
}

/// Picks the UI language from the phone's preferred languages.
///
/// English phone -> English. Any other language -> Marathi. A language the
/// user picked in the app takes precedence (see [LocaleController]).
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
      locale: ref.watch(localeControllerProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveAppLocale,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => _AppEffects(child: child!),
    );
  }
}

/// App-wide reactions that need localizations and the snack bar:
/// - shows auth notices (such as an expired email link) once;
/// - on a phone where the user never picked a language, uses the language
///   saved in their profile.
class _AppEffects extends ConsumerWidget {
  const _AppEffects({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authNoticeProvider, (_, reason) {
      if (reason == null) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage(l10n, AuthFailureException(reason))),
        ),
      );
      ref.read(authNoticeProvider.notifier).clear();
    });

    ref.listen<AppLanguage?>(
      currentAccountProvider.select((a) => a?.profile.preferredLanguage),
      (_, language) {
        if (language == null) return;
        if (ref.read(localeControllerProvider) != null) return;
        ref.read(localeControllerProvider.notifier).setLanguage(language.code);
      },
    );

    return child;
  }
}

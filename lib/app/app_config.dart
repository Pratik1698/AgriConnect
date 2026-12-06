import 'package:flutter/foundation.dart';

/// Where the app gets its data from.
enum DataSource {
  /// In-memory sample data. Used until the backend is chosen.
  fake,

  /// The real backend. Not implemented yet.
  remote;

  /// Parses a build setting value. Unknown values fail immediately with a
  /// clear message instead of silently falling back.
  static DataSource parse(String value) {
    return switch (value) {
      'fake' => DataSource.fake,
      'remote' => DataSource.remote,
      _ => throw ArgumentError.value(
        value,
        'DATA_SOURCE',
        'Must be "fake" or "remote"',
      ),
    };
  }
}

/// Build-time configuration.
///
/// Values come from `--dart-define`, for example:
/// `flutter run --dart-define=DATA_SOURCE=fake`.
/// Never put secrets here: everything in the app can be read by anyone who
/// has the APK.
abstract final class AppConfig {
  static const String _dataSourceValue = String.fromEnvironment(
    'DATA_SOURCE',
    defaultValue: 'fake',
  );

  /// The data source chosen at build time. Defaults to [DataSource.fake].
  static final DataSource dataSource = DataSource.parse(_dataSourceValue);

  /// Whether this build asked for the demo service catalogue
  /// (`--dart-define=AGRICONNECT_DEMO_CATALOG=true`). Off unless set.
  ///
  /// Asking is not enough: see [demoCatalogAllowed].
  static const bool demoCatalogRequested = bool.fromEnvironment(
    'AGRICONNECT_DEMO_CATALOG',
  );

  /// The backend environment named by `APP_ENV` (default `dev`), the same
  /// setting [BackendConfig.fromEnvironment] reads.
  static final AppEnvironment environment = AppEnvironment.parse(
    const String.fromEnvironment('APP_ENV', defaultValue: 'dev'),
  );
}

/// Whether the demo service catalogue may be shown.
///
/// Only when all three hold: the build [requested] it, it is a debug build
/// ([isDebug]), and it does not target production. Release builds never
/// show demo listings, whatever was requested.
bool demoCatalogAllowed({
  required bool requested,
  required bool isDebug,
  required AppEnvironment environment,
}) => requested && isDebug && environment != AppEnvironment.prod;

/// Which backend environment a build talks to.
enum AppEnvironment {
  /// The development Supabase project. Test data only.
  dev,

  /// The production Supabase project. Real users.
  prod;

  /// Parses the `APP_ENV` build setting. Unknown values are rejected.
  static AppEnvironment parse(String value) {
    return switch (value) {
      'dev' => AppEnvironment.dev,
      'prod' => AppEnvironment.prod,
      _ => throw const BackendConfigException(
        'APP_ENV must be "dev" or "prod".',
      ),
    };
  }
}

/// Thrown at startup when the backend configuration is invalid.
///
/// Messages never include the configured key.
class BackendConfigException implements Exception {
  const BackendConfigException(this.message);

  final String message;

  @override
  String toString() => 'BackendConfigException: $message';
}

/// Validated Supabase connection settings.
///
/// Values come from a local, Git-ignored JSON file passed with
/// `--dart-define-from-file=config/supabase.<env>.local.json`.
/// See `config/supabase.example.json`.
///
/// The publishable key is not a secret (it ships inside the APK and the
/// database is protected by row-level security). Secret and service-role
/// keys are rejected so they can never be built into the app.
@immutable
final class BackendConfig {
  const BackendConfig._({
    required this.environment,
    this.supabaseUrl,
    this.publishableKey,
  });

  /// Validates raw build settings. Throws [BackendConfigException] if
  /// anything is wrong.
  ///
  /// Leaving both [supabaseUrl] and [publishableKey] empty means "no
  /// backend": the app runs without Supabase. Release builds must target
  /// production and must have a backend.
  factory BackendConfig.validate({
    required String environment,
    required String supabaseUrl,
    required String publishableKey,
    required bool isRelease,
  }) {
    final env = AppEnvironment.parse(environment);

    final hasUrl = supabaseUrl.isNotEmpty;
    final hasKey = publishableKey.isNotEmpty;
    if (hasUrl != hasKey) {
      throw const BackendConfigException(
        'SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY must be set together.',
      );
    }

    if (isRelease) {
      if (env != AppEnvironment.prod) {
        throw const BackendConfigException(
          'Release builds must use APP_ENV "prod".',
        );
      }
      if (!hasUrl) {
        throw const BackendConfigException(
          'Release builds must have a backend configured.',
        );
      }
    }

    if (!hasUrl) {
      return BackendConfig._(environment: env);
    }

    if (!_supabaseUrlPattern.hasMatch(supabaseUrl)) {
      throw const BackendConfigException(
        'SUPABASE_URL must look exactly like '
        'https://<20-character-project-ref>.supabase.co '
        '(no trailing slash or spaces).',
      );
    }

    if (publishableKey.startsWith('sb_secret_')) {
      throw const BackendConfigException(
        'A secret key was supplied. Only the publishable key may be used '
        'in the app.',
      );
    }
    if (publishableKey.startsWith('eyJ')) {
      throw const BackendConfigException(
        'A JWT-style (legacy) key was supplied. Use the publishable key '
        '(sb_publishable_...).',
      );
    }
    if (!_publishableKeyPattern.hasMatch(publishableKey)) {
      throw const BackendConfigException(
        'SUPABASE_PUBLISHABLE_KEY must be a publishable key '
        '(sb_publishable_...).',
      );
    }

    return BackendConfig._(
      environment: env,
      supabaseUrl: supabaseUrl,
      publishableKey: publishableKey,
    );
  }

  /// Reads and validates the build settings of this build.
  factory BackendConfig.fromEnvironment() => BackendConfig.validate(
    environment: const String.fromEnvironment('APP_ENV', defaultValue: 'dev'),
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    publishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    isRelease: kReleaseMode,
  );

  static final RegExp _supabaseUrlPattern = RegExp(
    r'^https://[a-z0-9]{20}\.supabase\.co$',
  );
  static final RegExp _publishableKeyPattern = RegExp(
    r'^sb_publishable_[A-Za-z0-9_-]+$',
  );

  final AppEnvironment environment;

  /// The project URL, or null when no backend is configured.
  final String? supabaseUrl;

  /// The publishable key, or null when no backend is configured.
  final String? publishableKey;

  /// Whether a Supabase project is configured for this build.
  bool get isConfigured => supabaseUrl != null;
}

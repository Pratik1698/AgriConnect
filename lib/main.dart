import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/app_config.dart';
import 'core/backend/pkce_verifier_storage.dart';
import 'core/backend/supabase_bootstrap.dart';
import 'core/backend/supabase_providers.dart';
import 'core/formatting/formatters.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureWesternDigits();

  // Fails fast with a clear message if the build configuration is invalid.
  final backend = BackendConfig.fromEnvironment();
  final preferences = await SharedPreferences.getInstance();
  await removeLegacyPkceVerifier(preferences);

  SupabaseClient? client;
  PkceVerifierStorage? pkceStorage;
  if (backend.isConfigured) {
    pkceStorage = PkceVerifierStorage(environment: backend.environment);
    await initializeSupabase(backend, pkceStorage: pkceStorage);
    client = Supabase.instance.client;
  }

  runApp(
    buildAppRoot(
      preferences: preferences,
      supabaseClient: client,
      overrides: [pkceVerifierStorageProvider.overrideWithValue(pkceStorage)],
    ),
  );
}

import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/app_config.dart';
import 'core/backend/supabase_bootstrap.dart';
import 'core/formatting/formatters.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureWesternDigits();

  // Fails fast with a clear message if the build configuration is invalid.
  final backend = BackendConfig.fromEnvironment();
  if (backend.isConfigured) {
    await initializeSupabase(backend);
  }

  runApp(buildAppRoot());
}

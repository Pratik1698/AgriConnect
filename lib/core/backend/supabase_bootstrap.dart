import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/app_config.dart';
import 'secure_session_storage.dart';

/// Starts the Supabase client for a configured [config].
///
/// - The session is stored encrypted ([SecureSessionStorage]).
/// - Deep-link session detection is off: the app uses native sign-in, so no
///   incoming link may create a session.
/// - Supabase debug logging is off, so auth details never reach the logs.
Future<void> initializeSupabase(BackendConfig config) async {
  final url = config.supabaseUrl;
  final key = config.publishableKey;
  if (url == null || key == null) {
    throw StateError('initializeSupabase called without a backend config');
  }

  await Supabase.initialize(
    url: url,
    publishableKey: key,
    authOptions: FlutterAuthClientOptions(
      localStorage: SecureSessionStorage(environment: config.environment),
      detectSessionInUri: false,
    ),
    debug: false,
  );
}

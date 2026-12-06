import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/app_config.dart';
import 'auth_callback.dart';
import 'pkce_verifier_storage.dart';
import 'secure_session_storage.dart';

/// Starts the Supabase client for a configured [config].
///
/// - The session is stored encrypted ([SecureSessionStorage]), and so is
///   the PKCE verifier of email links ([pkceStorage]).
/// - Email links (confirmation, password reset) come back through the
///   [AuthCallback] deep link. Only that exact link is exchanged for a
///   session; every other incoming link is ignored. The exchange uses PKCE,
///   so a link intercepted by another app cannot be turned into a session.
/// - Supabase debug logging is off, so auth details never reach the logs.
Future<void> initializeSupabase(
  BackendConfig config, {
  required PkceVerifierStorage pkceStorage,
}) async {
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
      pkceAsyncStorage: pkceStorage,
      detectSessionInUri: true,
      detectSessionInUriPredicate: AuthCallback.matches,
    ),
    debug: false,
  );
}

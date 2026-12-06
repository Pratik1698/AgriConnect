// Checks that this build can reach the configured Supabase project.
//
// Run on a device or emulator with the local, Git-ignored config:
//   flutter test integration_test/supabase_connection_test.dart \
//     -d emulator-5554 --dart-define-from-file=config/supabase.dev.local.json
//
// Read-only: one Auth health request and one query for a table that does not
// exist. Nothing is created and nobody signs in.
//
// Failure messages contain only an outcome category, an HTTP status or an
// error code. They never contain the URL, the key, headers or server text.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:agriconnect/app/app_config.dart';
import 'package:agriconnect/core/backend/secure_session_storage.dart';
import 'package:agriconnect/core/backend/pkce_verifier_storage.dart';
import 'package:agriconnect/core/backend/supabase_bootstrap.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _timeout = Duration(seconds: 15);

/// A table name that must not exist. Querying it is read-only.
const _probeTable = 'agriconnect_connection_probe';

/// PostgREST codes meaning "the API answered: this table does not exist".
const _missingTableCodes = {'PGRST205', '42P01'};

/// Describes a non-HTTP failure without exposing its message, which can
/// contain the URL.
String _describeFailure(Object error) => switch (error) {
  TimeoutException() => 'timeout (no answer within ${_timeout.inSeconds} s)',
  SocketException() => 'unreachable (network or DNS failure)',
  HandshakeException() => 'unreachable (TLS handshake failed)',
  _ when error.runtimeType.toString() == 'ClientException' =>
    'unreachable (HTTP client error)',
  _ => 'unexpected (${error.runtimeType})',
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late BackendConfig config;

  setUpAll(() async {
    config = BackendConfig.fromEnvironment();
    if (!config.isConfigured) {
      fail(
        'not configured: run with '
        '--dart-define-from-file=config/supabase.dev.local.json',
      );
    }
    await initializeSupabase(
      config,
      pkceStorage: PkceVerifierStorage(environment: config.environment),
    );
  });

  test('1. configuration targets the development project', () {
    expect(config.isConfigured, isTrue);
    expect(
      config.environment,
      AppEnvironment.dev,
      reason: 'APP_ENV must be "dev" for this check',
    );
  });

  test('2. Supabase starts with nobody signed in', () {
    expect(Supabase.instance.client.auth.currentSession, isNull);
  });

  test('3. Auth service answers the health check with our key', () async {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final request = await client
          .getUrl(Uri.parse('${config.supabaseUrl}/auth/v1/health'))
          .timeout(_timeout);
      request.headers.set('apikey', config.publishableKey!);
      final response = await request.close().timeout(_timeout);
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode == 401 || response.statusCode == 403) {
        fail('key rejected (HTTP ${response.statusCode})');
      }
      expect(
        response.statusCode,
        200,
        reason: 'unexpected (HTTP ${response.statusCode})',
      );
      expect(
        () => jsonDecode(body) as Map<String, dynamic>,
        returnsNormally,
        reason: 'unexpected (health response is not a JSON object)',
      );
    } on TestFailure {
      rethrow;
    } catch (error) {
      fail(_describeFailure(error));
    } finally {
      client.close(force: true);
    }
  });

  test('4. Data API answers through the app client', () async {
    try {
      await Supabase.instance.client
          .from(_probeTable)
          .select()
          .limit(1)
          .timeout(_timeout);
      fail('unexpected (probe table "$_probeTable" exists)');
    } on PostgrestException catch (error) {
      final code = error.code;
      if (_missingTableCodes.contains(code)) {
        return; // Reached PostgREST with an accepted key.
      }
      if (code == '401' ||
          code == '403' ||
          error.message.contains('Invalid API key')) {
        fail('key rejected (code ${code ?? 'none'})');
      }
      fail('unexpected (PostgREST code ${code ?? 'none'})');
    } on TestFailure {
      rethrow;
    } catch (error) {
      fail(_describeFailure(error));
    }
  });

  test('5. no session was stored', () async {
    final stored = await const FlutterSecureStorage().read(
      key: SecureSessionStorage.keyFor(AppEnvironment.dev),
    );
    expect(stored, isNull);
  });
}

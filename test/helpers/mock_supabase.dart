import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A made-up project URL. Requests never leave the test: [MockClient]
/// answers them.
const String testSupabaseUrl = 'https://abcdefghijklmnopqrst.supabase.co';
const String testPublishableKey = 'sb_publishable_test_only';

/// PKCE verifier storage kept in memory.
class MemoryAsyncStorage extends GotrueAsyncStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> getItem({required String key}) async => values[key];

  @override
  Future<void> removeItem({required String key}) async => values.remove(key);

  @override
  Future<void> setItem({required String key, required String value}) async =>
      values[key] = value;
}

/// A real Supabase client whose HTTP traffic goes to [handler].
SupabaseClient mockSupabaseClient(
  MockClientHandler handler, {
  GotrueAsyncStorage? pkceStorage,
}) {
  // PostgREST reads `response.request`, which MockClient leaves empty.
  Future<http.Response> withRequest(http.Request request) async {
    final response = await handler(request);
    return http.Response.bytes(
      response.bodyBytes,
      response.statusCode,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
      request: request,
    );
  }

  final client = SupabaseClient(
    testSupabaseUrl,
    testPublishableKey,
    httpClient: MockClient(withRequest),
    authOptions: AuthClientOptions(
      autoRefreshToken: false,
      pkceAsyncStorage: pkceStorage ?? MemoryAsyncStorage(),
    ),
  );
  return client;
}

/// A JSON response the way Supabase sends it.
http.Response jsonResponse(Object? body, [int status = 200]) {
  return http.Response(
    jsonEncode(body),
    status,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'x-supabase-api-version': '2024-01-01',
    },
  );
}

Map<String, Object?> testUserJson(String id, String email) => {
  'id': id,
  'aud': 'authenticated',
  'role': 'authenticated',
  'email': email,
  'app_metadata': <String, Object?>{},
  'user_metadata': <String, Object?>{},
  'created_at': '2026-12-06T00:00:00Z',
};

Map<String, Object?> testSessionJson(String id, String email) => {
  'access_token': 'test-access-token',
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'test-refresh-token',
  'user': testUserJson(id, email),
};

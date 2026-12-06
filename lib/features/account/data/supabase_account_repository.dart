import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/postgrest_error_mapper.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/account.dart';
import '../domain/account_repository.dart';

/// [AccountRepository] backed by the Supabase database.
///
/// Uses the tables and functions from
/// `supabase/migrations/20261206000001_phase1_profiles_roles.sql`.
class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(
    this._client, {
    this.requestTimeout = const Duration(seconds: 20),
  });

  final SupabaseClient _client;
  final Duration requestTimeout;

  @override
  Future<Account> loadAccount(String userId) {
    return _call(() async {
      // Creates the profile if registration was interrupted, then returns it.
      final row = await _client.rpc<dynamic>('ensure_my_profile');
      final profile = UserProfile.fromRow(_singleRow(row));
      if (profile.id != userId) {
        throw const UnauthorizedException('profile belongs to another user');
      }
      final roles = await _client
          .from('user_roles')
          .select('role')
          .eq('user_id', userId);
      return Account(profile: profile, roles: _parseRoles(roles));
    });
  }

  @override
  Future<UserProfile> saveProfile(String userId, ProfileDraft draft) {
    return _call(() async {
      final row = await _client
          .from('profiles')
          .update({
            'display_name': normalizeDisplayName(draft.displayName),
            'district': draft.district.code,
            'preferred_language': draft.preferredLanguage.code,
          })
          .eq('id', userId)
          .select()
          .single();
      return UserProfile.fromRow(row);
    });
  }

  @override
  Future<Set<AppRole>> addRole(AppRole role) {
    return _call(() async {
      final result = await _client.rpc<dynamic>(
        'add_my_role',
        params: {'p_role': role.code},
      );
      if (result is! List) {
        throw const FormatException('add_my_role did not return a list');
      }
      return result
          .map((code) => AppRole.fromCode(code as String?))
          .nonNulls
          .toSet();
    });
  }

  Future<T> _call<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(requestTimeout);
    } on FormatException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        UnknownAppException('unexpected response: ${error.message}'),
        stackTrace,
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(mapDataError(error), stackTrace);
    }
  }

  static Map<String, dynamic> _singleRow(Object? response) {
    if (response is Map<String, dynamic>) return response;
    if (response is List && response.length == 1) {
      final first = response.first;
      if (first is Map<String, dynamic>) return first;
    }
    throw const FormatException('expected one profile row');
  }

  static Set<AppRole> _parseRoles(List<Map<String, dynamic>> rows) {
    return rows
        .map((row) => AppRole.fromCode(row['role'] as String?))
        .nonNulls
        .toSet();
  }
}

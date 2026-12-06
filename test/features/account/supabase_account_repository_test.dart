import 'dart:async';
import 'dart:convert';

import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/features/account/data/supabase_account_repository.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../helpers/mock_supabase.dart';

const _userId = '22222222-2222-4222-8222-222222222222';

Map<String, Object?> _profileRow({
  String id = _userId,
  String? name,
  String? district,
  String? language,
}) => {
  'id': id,
  'display_name': name,
  'district': district,
  'preferred_language': language,
  'created_at': '2026-12-06T00:00:00Z',
  'updated_at': '2026-12-06T00:00:00Z',
};

void main() {
  late List<http.Request> requests;
  late SupabaseAccountRepository repository;

  void useServer(FutureOr<http.Response> Function(http.Request) respond) {
    requests = [];
    final client = mockSupabaseClient((request) async {
      requests.add(request);
      return respond(request);
    });
    addTearDown(client.dispose);
    repository = SupabaseAccountRepository(
      client,
      requestTimeout: const Duration(milliseconds: 200),
    );
  }

  group('loadAccount', () {
    test('ensures the profile exists, then reads own roles', () async {
      useServer((request) {
        if (request.url.path == '/rest/v1/rpc/ensure_my_profile') {
          return jsonResponse(
            _profileRow(name: 'Ramesh', district: 'satara', language: 'mr'),
          );
        }
        if (request.url.path == '/rest/v1/user_roles') {
          return jsonResponse([
            {'role': 'farmer'},
            {'role': 'future_role'},
          ]);
        }
        return http.Response('', 404);
      });

      final account = await repository.loadAccount(_userId);

      expect(requests[0].method, 'POST');
      expect(requests[0].url.path, '/rest/v1/rpc/ensure_my_profile');
      expect(requests[1].url.queryParameters['user_id'], 'eq.$_userId');
      expect(account.profile.displayName, 'Ramesh');
      expect(account.profile.district, District.satara);
      // Unknown role codes are ignored.
      expect(account.roles, {AppRole.farmer});
    });

    test(
      'interrupted registration: an empty profile needs onboarding',
      () async {
        useServer((request) {
          if (request.url.path == '/rest/v1/rpc/ensure_my_profile') {
            return jsonResponse(_profileRow());
          }
          return jsonResponse(<Object>[]);
        });
        final account = await repository.loadAccount(_userId);
        expect(account.needsProfile, isTrue);
        expect(account.needsRole, isTrue);
      },
    );

    test('a profile of another user is refused', () async {
      useServer((_) => jsonResponse(_profileRow(id: 'someone-else')));
      await expectLater(
        repository.loadAccount(_userId),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('migration not applied -> ServerException', () async {
      useServer(
        (_) => jsonResponse({
          'code': 'PGRST202',
          'message': 'Could not find the function public.ensure_my_profile',
        }, 404),
      );
      await expectLater(
        repository.loadAccount(_userId),
        throwsA(isA<ServerException>()),
      );
    });

    test('expired login -> UnauthorizedException', () async {
      useServer(
        (_) =>
            jsonResponse({'code': 'PGRST303', 'message': 'JWT expired'}, 401),
      );
      await expectLater(
        repository.loadAccount(_userId),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('no network -> NoConnectionException', () async {
      useServer((_) => throw http.ClientException('Failed host lookup'));
      await expectLater(
        repository.loadAccount(_userId),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('unexpected response -> UnknownAppException', () async {
      useServer((_) => jsonResponse('not a row'));
      await expectLater(
        repository.loadAccount(_userId),
        throwsA(isA<UnknownAppException>()),
      );
    });

    test('slow server -> RequestTimeoutException', () async {
      useServer((_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
        return jsonResponse(_profileRow());
      });
      await expectLater(
        repository.loadAccount(_userId),
        throwsA(isA<RequestTimeoutException>()),
      );
    });
  });

  group('saveProfile', () {
    test('updates only the editable columns of own row', () async {
      useServer(
        (_) => jsonResponse(
          _profileRow(name: 'Ramesh Patil', district: 'pune', language: 'en'),
        ),
      );
      final profile = await repository.saveProfile(
        _userId,
        const ProfileDraft(
          displayName: '  Ramesh   Patil ',
          district: District.pune,
          preferredLanguage: AppLanguage.en,
        ),
      );
      final request = requests.single;
      expect(request.method, 'PATCH');
      expect(request.url.path, '/rest/v1/profiles');
      expect(request.url.queryParameters['id'], 'eq.$_userId');
      expect(jsonDecode(request.body), {
        'display_name': 'Ramesh Patil',
        'district': 'pune',
        'preferred_language': 'en',
      });
      expect(profile.isComplete, isTrue);
    });

    test('database check failure -> ValidationException', () async {
      useServer(
        (_) =>
            jsonResponse({'code': '23514', 'message': 'check violation'}, 400),
      );
      await expectLater(
        repository.saveProfile(
          _userId,
          const ProfileDraft(
            displayName: 'x',
            district: District.pune,
            preferredLanguage: AppLanguage.en,
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('addRole', () {
    test('calls add_my_role and returns all roles', () async {
      useServer((_) => jsonResponse(['farmer', 'service_provider']));
      final roles = await repository.addRole(AppRole.serviceProvider);
      final request = requests.single;
      expect(request.url.path, '/rest/v1/rpc/add_my_role');
      expect(jsonDecode(request.body), {'p_role': 'service_provider'});
      expect(roles, {AppRole.farmer, AppRole.serviceProvider});
    });

    test('refused by the database -> UnauthorizedException', () async {
      useServer(
        (_) => jsonResponse({
          'code': '42501',
          'message': 'role cannot be self-assigned',
        }, 403),
      );
      await expectLater(
        repository.addRole(AppRole.farmer),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });
}

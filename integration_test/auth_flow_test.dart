// Phase 1 checks against the hosted DEVELOPMENT project: sign-in, profile,
// roles, row-level security and sign-out, using the real repositories.
//
// SKIPPED BY DEFAULT, because it changes the test account's profile and
// roles on the development project. Running it needs the project owner's
// approval and one dedicated, confirmed test account whose email contains
// "agriconnect-test" (for example agriconnect-test+1@<team domain>). The
// Phase 1 migration is already applied to the development project.
//
// Run (once approved):
//   flutter test integration_test/auth_flow_test.dart -d emulator-5554 \
//     --dart-define-from-file=config/supabase.dev.local.json \
//     --dart-define=RUN_HOSTED_AUTH_TESTS=true \
//     --dart-define=AUTH_TEST_EMAIL=<test account email> \
//     --dart-define=AUTH_TEST_PASSWORD=<test account password>
//
// Data: the test signs in as the test account and writes only that
// account's own profile and roles (a fixed test name, district Pune, role
// farmer). Running it again changes nothing further. Roles cannot be removed
// by any client, by design; deleting the test account in the dashboard
// removes its profile and roles (on delete cascade).
//
// Messages never contain the URL, key, email, password or server text.

import 'package:agriconnect/app/app_config.dart';
import 'package:agriconnect/core/backend/pkce_verifier_storage.dart';
import 'package:agriconnect/core/backend/supabase_bootstrap.dart';
import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/features/account/data/supabase_account_repository.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/auth/data/supabase_auth_repository.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _enabled = bool.fromEnvironment('RUN_HOSTED_AUTH_TESTS');
const _email = String.fromEnvironment('AUTH_TEST_EMAIL');
const _password = String.fromEnvironment('AUTH_TEST_PASSWORD');

const _skipReason =
    'Off by default: runs only with RUN_HOSTED_AUTH_TESTS=true and an '
    'approved test account, because it changes the profile and roles of '
    'that account on the development project (see the comment at the top '
    'of this file).';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late SupabaseAuthRepository auth;
  late SupabaseAccountRepository accounts;
  late SupabaseClient client;

  setUpAll(() async {
    if (!_enabled) return;
    final config = BackendConfig.fromEnvironment();
    if (!config.isConfigured || config.environment != AppEnvironment.dev) {
      fail('refusing to run: only the development project may be used');
    }
    if (!_email.contains('agriconnect-test') || _password.isEmpty) {
      fail(
        'refusing to run: AUTH_TEST_EMAIL must be the dedicated test account',
      );
    }
    await initializeSupabase(
      config,
      pkceStorage: PkceVerifierStorage(environment: config.environment),
    );
    client = Supabase.instance.client;
    auth = SupabaseAuthRepository(client.auth);
    accounts = SupabaseAccountRepository(client);
    await auth.signOut();
  });

  group('hosted Phase 1 flow', skip: _enabled ? false : _skipReason, () {
    late String userId;

    test('1. wrong password is refused with invalidCredentials', () async {
      await expectLater(
        auth.signIn(email: _email, password: '${_password}x-wrong'),
        throwsA(
          isA<AuthFailureException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.invalidCredentials,
          ),
        ),
      );
    });

    test('2. the test account signs in', () async {
      await auth.signIn(email: _email, password: _password);
      final status = auth.currentStatus;
      expect(status, isA<SignedIn>());
      userId = status.userId!;
    });

    test('3. the profile exists and loading is idempotent', () async {
      final first = await accounts.loadAccount(userId);
      final second = await accounts.loadAccount(userId);
      expect(first.profile.id, userId);
      expect(second.profile.id, userId);
    });

    test('4. the profile can be saved', () async {
      final saved = await accounts.saveProfile(
        userId,
        const ProfileDraft(
          displayName: 'AgriConnect Test User',
          district: District.pune,
          preferredLanguage: AppLanguage.en,
        ),
      );
      expect(saved.isComplete, isTrue);
    });

    test('5. a role can be added, twice without change', () async {
      final once = await accounts.addRole(AppRole.farmer);
      final twice = await accounts.addRole(AppRole.farmer);
      expect(once, contains(AppRole.farmer));
      expect(twice, once);
    });

    test('6. row-level security: only own rows are visible', () async {
      final profiles = await client.from('profiles').select('id');
      expect(profiles.map((row) => row['id']).toSet(), {userId});
      final roles = await client.from('user_roles').select('user_id');
      expect(roles.map((row) => row['user_id']).toSet(), {userId});
    });

    test('7. roles cannot be inserted directly or invented', () async {
      await expectLater(
        client.from('user_roles').insert({
          'user_id': userId,
          'role': 'service_provider',
        }),
        throwsA(isA<PostgrestException>()),
      );
      await expectLater(
        client.rpc<dynamic>('add_my_role', params: {'p_role': 'admin'}),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '22023'),
        ),
      );
    });

    test('8. sign-out removes the session', () async {
      await auth.signOut();
      expect(auth.currentStatus, const SignedOut());
      expect(client.auth.currentSession, isNull);
    });
  });
}

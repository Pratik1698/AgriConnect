import 'dart:async';

import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/account/domain/account_repository.dart';
import 'package:agriconnect/features/auth/domain/auth_repository.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:agriconnect/features/auth/domain/auth_validators.dart';

/// In-memory [AuthRepository] for tests only. Records calls and can be told
/// to fail.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthStatus initial = const SignedOut()})
    : _status = initial;

  AuthStatus _status;
  final _changes = StreamController<AuthStatus>.broadcast();

  /// Calls made, for example `signIn:farmer@example.com`.
  final List<String> calls = [];

  /// Thrown (once) by the next call when set.
  Object? nextError;

  /// Delays every call until completed, to test busy states.
  Completer<void>? gate;

  SignUpResult signUpResult = SignUpResult.confirmationRequired;
  String userIdForSignIn = 'user-1';

  /// Simulates a status change reported by the backend.
  void emit(AuthStatus status) {
    _status = status;
    _changes.add(status);
  }

  /// Simulates an error on the status stream (for example a bad email link).
  void emitError(Object error) => _changes.addError(error);

  Future<void> _step(String call) async {
    calls.add(call);
    await gate?.future;
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  @override
  AuthStatus get currentStatus => _status;

  @override
  Stream<AuthStatus> statusChanges() => _changes.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _step('signIn:${normalizeEmail(email)}');
    emit(SignedIn(userId: userIdForSignIn, email: normalizeEmail(email)));
  }

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
  }) async {
    await _step('signUp:${normalizeEmail(email)}');
    if (signUpResult == SignUpResult.signedIn) {
      emit(SignedIn(userId: userIdForSignIn, email: normalizeEmail(email)));
    }
    return signUpResult;
  }

  @override
  Future<void> signOut() async {
    await _step('signOut');
    emit(const SignedOut());
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _step('sendPasswordReset:${normalizeEmail(email)}');

  @override
  Future<void> updatePassword(String newPassword) => _step('updatePassword');

  /// When true, [signOutEverywhere] fails like an unreachable server, after
  /// removing the local session (as Supabase does).
  bool signOutEverywhereFails = false;

  @override
  Future<void> signOutEverywhere() async {
    calls.add('signOutEverywhere');
    await gate?.future;
    emit(const SignedOut());
    if (signOutEverywhereFails) throw const NoConnectionException();
  }

  @override
  Future<void> resendConfirmation(String email) =>
      _step('resendConfirmation:${normalizeEmail(email)}');

  Future<void> close() => _changes.close();
}

/// In-memory [AccountRepository] for tests only, behaving like the
/// database functions (idempotent profile creation and role assignment).
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository({
    this.displayName,
    this.district,
    this.preferredLanguage,
    Set<AppRole>? roles,
  }) : roles = roles ?? {};

  String? displayName;
  District? district;
  AppLanguage? preferredLanguage;
  Set<AppRole> roles;

  final List<String> calls = [];

  /// Thrown (once) by the next call when set.
  Object? nextError;

  void _step(String call) {
    calls.add(call);
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  UserProfile _profile(String userId) => UserProfile(
    id: userId,
    displayName: displayName,
    district: district,
    preferredLanguage: preferredLanguage,
  );

  String _userId = 'user-1';

  @override
  Future<Account> loadAccount(String userId) async {
    _step('loadAccount:$userId');
    _userId = userId;
    return Account(profile: _profile(userId), roles: {...roles});
  }

  @override
  Future<UserProfile> saveProfile(String userId, ProfileDraft draft) async {
    _step('saveProfile:$userId');
    if (validateDisplayName(draft.displayName) != null) {
      throw const ValidationException('name');
    }
    displayName = normalizeDisplayName(draft.displayName);
    district = draft.district;
    preferredLanguage = draft.preferredLanguage;
    return _profile(userId);
  }

  @override
  Future<Set<AppRole>> addRole(AppRole role) async {
    _step('addRole:${role.code}');
    roles = {...roles, role};
    return {...roles};
  }

  String get lastUserId => _userId;
}

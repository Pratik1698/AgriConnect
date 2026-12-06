import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/auth_callback.dart';
import '../../../core/backend/pkce_verifier_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_status.dart';
import '../domain/auth_validators.dart';
import 'auth_error_mapper.dart';

/// [AuthRepository] backed by Supabase Auth (email and password).
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(
    this._auth, {
    this.requestTimeout = const Duration(seconds: 20),
    this._pkceStorage,
  });

  final GoTrueClient _auth;

  /// The storage Supabase keeps email-link verifiers in (the same instance
  /// given to Supabase), or null in tests that do not need it.
  final PkceVerifierStorage? _pkceStorage;

  /// How long to wait for the server before showing a timeout message.
  final Duration requestTimeout;

  @override
  AuthStatus get currentStatus => _statusFor(null, _auth.currentSession);

  @override
  Stream<AuthStatus> statusChanges() {
    return _auth.onAuthStateChange.transform(
      StreamTransformer<AuthState, AuthStatus>.fromHandlers(
        handleData: (state, sink) =>
            sink.add(_statusFor(state.event, state.session)),
        handleError: (error, stackTrace, sink) {
          final mapped = mapAuthLinkError(error);
          if (mapped != null) sink.addError(mapped, stackTrace);
        },
      ),
    );
  }

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _emailRequest(
      () => _auth.signUp(
        email: normalizeEmail(email),
        password: password,
        emailRedirectTo: AuthCallback.url,
      ),
    );
    return response.session == null
        ? SignUpResult.confirmationRequired
        : SignUpResult.signedIn;
  }

  @override
  Future<void> signIn({required String email, required String password}) {
    return _call(
      () => _auth.signInWithPassword(
        email: normalizeEmail(email),
        password: password,
      ),
    );
  }

  @override
  Future<void> signOut() async {
    try {
      await _call(_auth.signOut);
    } catch (_) {
      // Supabase removes the local session before contacting the server.
      // If that worked, the user is signed out on this phone; the server
      // session simply expires on its own.
      if (_auth.currentSession != null) rethrow;
    }
  }

  @override
  Future<void> signOutEverywhere() {
    // Supabase removes the local session first, then asks the server to
    // revoke all of the account's sessions (refresh tokens). Server
    // errors are reported so the caller never assumes they were revoked.
    return _call(() => _auth.signOut(scope: SignOutScope.global));
  }

  @override
  Future<void> sendPasswordReset(String email) {
    return _emailRequest(
      () => _auth.resetPasswordForEmail(
        normalizeEmail(email),
        redirectTo: AuthCallback.url,
      ),
    );
  }

  @override
  Future<void> updatePassword(String newPassword) {
    return _call(() => _auth.updateUser(UserAttributes(password: newPassword)));
  }

  @override
  Future<void> resendConfirmation(String email) {
    return _emailRequest(
      () => _auth.resend(
        type: OtpType.signup,
        email: normalizeEmail(email),
        emailRedirectTo: AuthCallback.url,
      ),
    );
  }

  Future<T> _call<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(requestTimeout);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(mapAuthError(error), stackTrace);
    }
  }

  /// Runs a request that makes Supabase send an email with a link.
  ///
  /// Supabase stores a new link verifier before sending the request. If
  /// the server then refuses the request (an HTTP 4xx answer such as "too
  /// many attempts"), no email with that verifier exists, so the earlier
  /// verifier is put back: the link in the email sent before keeps working.
  /// After a timeout or a network failure the email may have been sent, so
  /// the new verifier is kept.
  Future<T> _emailRequest<T>(Future<T> Function() action) async {
    final storage = _pkceStorage;
    storage?.forgetLastWrite();
    try {
      return await action().timeout(requestTimeout);
    } catch (error, stackTrace) {
      if (storage != null && _refusedByServer(error)) {
        try {
          await storage.undoLastWrite();
        } on Object {
          // Keep reporting the original error.
        }
      }
      Error.throwWithStackTrace(mapAuthError(error), stackTrace);
    }
  }

  /// Whether the server answered and refused the request (HTTP 4xx).
  static bool _refusedByServer(Object error) {
    if (error is! AuthException) return false;
    final status = int.tryParse(error.statusCode ?? '');
    return status != null && status >= 400 && status < 500;
  }

  static AuthStatus _statusFor(AuthChangeEvent? event, Session? session) {
    if (session == null) return const SignedOut();
    final user = session.user;
    if (event == AuthChangeEvent.passwordRecovery) {
      return RecoveringPassword(userId: user.id, email: user.email);
    }
    return SignedIn(userId: user.id, email: user.email);
  }
}

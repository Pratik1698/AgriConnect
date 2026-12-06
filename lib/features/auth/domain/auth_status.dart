import 'package:flutter/foundation.dart';

/// Who is using the app right now, as far as authentication is concerned.
///
/// This only says whether someone is signed in. What they may do (their
/// roles) always comes from the database.
@immutable
sealed class AuthStatus {
  const AuthStatus();

  /// The signed-in user's id, or null when nobody is signed in.
  String? get userId;
}

/// Nobody is signed in.
final class SignedOut extends AuthStatus {
  const SignedOut();

  @override
  String? get userId => null;

  @override
  bool operator ==(Object other) => other is SignedOut;

  @override
  int get hashCode => (SignedOut).hashCode;
}

/// A user is signed in with a valid session.
final class SignedIn extends AuthStatus {
  const SignedIn({required this.userId, this.email});

  @override
  final String userId;

  /// The account email, when known. Shown on the account screen only.
  final String? email;

  @override
  bool operator ==(Object other) =>
      other is SignedIn && other.userId == userId && other.email == email;

  @override
  int get hashCode => Object.hash(SignedIn, userId, email);
}

/// The user opened a password-reset link. They have a session but must set
/// a new password before using the app.
final class RecoveringPassword extends AuthStatus {
  const RecoveringPassword({required this.userId, this.email});

  @override
  final String userId;

  final String? email;

  @override
  bool operator ==(Object other) =>
      other is RecoveringPassword &&
      other.userId == userId &&
      other.email == email;

  @override
  int get hashCode => Object.hash(RecoveringPassword, userId, email);
}

/// Combines the [current] status with an [incoming] status reported by the
/// backend.
///
/// Password recovery is "sticky": while the user is resetting the password,
/// routine events for the same user (token refresh, user updated) do not
/// let them skip the reset screen. Recovery ends only when the password is
/// saved (which signs the user out everywhere), the user signs out, or
/// another user signs in.
AuthStatus nextAuthStatus(AuthStatus current, AuthStatus incoming) {
  if (current is RecoveringPassword &&
      incoming is SignedIn &&
      incoming.userId == current.userId) {
    return current;
  }
  return incoming;
}

/// The status at startup, given the session Supabase restored and the user
/// id of an unfinished password reset saved on the phone (if any).
///
/// A restored session of the user who was resetting their password goes
/// back to [RecoveringPassword], so closing the app does not skip the reset.
AuthStatus restorePendingRecovery(AuthStatus restored, String? pendingUserId) {
  if (restored is SignedIn && restored.userId == pendingUserId) {
    return RecoveringPassword(userId: restored.userId, email: restored.email);
  }
  return restored;
}

/// The user id whose unfinished password reset must be remembered for
/// [status], or null when nothing should be remembered.
String? pendingRecoveryUserId(AuthStatus status) =>
    status is RecoveringPassword ? status.userId : null;

import 'auth_status.dart';

/// What happened after a registration request.
enum SignUpResult {
  /// The account is active and the user is signed in.
  signedIn,

  /// The user must open the confirmation email first.
  ///
  /// Also returned when the email already has an account, because the
  /// backend deliberately does not reveal which emails are registered.
  confirmationRequired,
}

/// Email and password authentication.
///
/// Every method throws an `AppException` (usually an
/// `AuthFailureException`) on failure, never a backend-specific error.
abstract interface class AuthRepository {
  /// The status right now, including a session restored from the phone.
  AuthStatus get currentStatus;

  /// Status changes reported by the backend (sign-in, sign-out, password
  /// recovery link, session expired).
  ///
  /// Emits an `AuthFailureException` error when an email link could not be
  /// used (expired, already used or opened on another phone).
  Stream<AuthStatus> statusChanges();

  Future<SignUpResult> signUp({
    required String email,
    required String password,
  });

  Future<void> signIn({required String email, required String password});

  /// Signs out on this phone. Always removes the local session, even when
  /// the server cannot be reached.
  Future<void> signOut();

  /// Sends a password-reset link. Succeeds whether or not the account
  /// exists, so the app never reveals which emails are registered.
  Future<void> sendPasswordReset(String email);

  /// Sets a new password for the signed-in user.
  Future<void> updatePassword(String newPassword);

  /// Ends every session of the account on every device, including this
  /// one, by revoking them on the server. The session on this phone is
  /// removed even when the server cannot be reached; in that case this
  /// throws, and sessions on other devices may still be active.
  Future<void> signOutEverywhere();

  /// Sends the sign-up confirmation email again.
  Future<void> resendConfirmation(String email);
}

import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';

/// Translates a Supabase Auth error into an [AppException].
///
/// The debug message holds only the error code and HTTP status, never the
/// server's message text, which may echo the email address.
AppException mapAuthError(Object error) {
  if (error is AppException) return error;
  if (error is TimeoutException) return const RequestTimeoutException();
  if (error is SocketException || error is http.ClientException) {
    return const NoConnectionException();
  }
  if (error is! AuthException) return const UnknownAppException();

  final debug = 'code=${error.code} status=${error.statusCode}';
  final status = int.tryParse(error.statusCode ?? '');

  if (error is AuthWeakPasswordException) {
    return AuthFailureException(AuthFailureReason.weakPassword, debug);
  }
  if (error is AuthSessionMissingException) {
    return UnauthorizedException(debug);
  }
  if (error is AuthRetryableFetchException) {
    // No status means the request never got an answer (no network).
    if (status == null) return NoConnectionException(debug);
    if (status == 429) {
      return AuthFailureException(AuthFailureReason.rateLimited, debug);
    }
    return ServerException(debug);
  }

  final reason = _reasonForCode(error.code);
  if (reason != null) return AuthFailureException(reason, debug);

  switch (error.code) {
    case 'session_not_found' ||
        'session_expired' ||
        'refresh_token_not_found' ||
        'refresh_token_already_used' ||
        'bad_jwt' ||
        'no_authorization' ||
        'user_not_found':
      return UnauthorizedException(debug);
    case 'validation_failed' || 'email_address_invalid' || 'bad_json':
      return ValidationException(debug);
  }

  if (status == 429) {
    return AuthFailureException(AuthFailureReason.rateLimited, debug);
  }
  if (status == 401 || status == 403) return UnauthorizedException(debug);
  if (status != null && status >= 500) return ServerException(debug);
  if (status == 400 || status == 422) return ValidationException(debug);
  return UnknownAppException(debug);
}

/// Translates an error from opening an email link (reported on the auth
/// state stream) into an [AppException].
///
/// Returns null for errors that are not about a link: a failed background
/// token refresh is retried by Supabase and needs no message.
AppException? mapAuthLinkError(Object error) {
  if (error is AuthRetryableFetchException) return null;
  if (error is AuthException) {
    return AuthFailureException(
      AuthFailureReason.linkInvalid,
      'code=${error.code} status=${error.statusCode}',
    );
  }
  return null;
}

AuthFailureReason? _reasonForCode(String? code) {
  return switch (code) {
    'invalid_credentials' => AuthFailureReason.invalidCredentials,
    'email_not_confirmed' => AuthFailureReason.emailNotConfirmed,
    'user_already_exists' ||
    'email_exists' => AuthFailureReason.emailAlreadyRegistered,
    'weak_password' => AuthFailureReason.weakPassword,
    'over_email_send_rate_limit' ||
    'over_request_rate_limit' ||
    'over_sms_send_rate_limit' => AuthFailureReason.rateLimited,
    'same_password' => AuthFailureReason.samePassword,
    'otp_expired' ||
    'flow_state_expired' ||
    'flow_state_not_found' ||
    'bad_code_verifier' => AuthFailureReason.linkInvalid,
    'signup_disabled' ||
    'email_provider_disabled' => AuthFailureReason.signupDisabled,
    _ => null,
  };
}

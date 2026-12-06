import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors/app_exception.dart';

/// Translates a database (PostgREST) error into an [AppException].
///
/// The debug message holds only the error code, never row data.
AppException mapDataError(Object error) {
  if (error is AppException) return error;
  if (error is TimeoutException) return const RequestTimeoutException();
  if (error is SocketException || error is http.ClientException) {
    return const NoConnectionException();
  }
  if (error is AuthException) {
    // The session could not be refreshed before the request.
    if (error is AuthRetryableFetchException && error.statusCode == null) {
      return const NoConnectionException();
    }
    return UnauthorizedException('auth code=${error.code}');
  }
  if (error is! PostgrestException) return const UnknownAppException();

  final code = error.code;
  final debug = 'code=$code';
  switch (code) {
    // Not allowed, or the login expired, or the user no longer exists.
    case '42501' ||
        'PGRST301' ||
        'PGRST302' ||
        'PGRST303' ||
        '23503' ||
        '401' ||
        '403':
      return UnauthorizedException(debug);
    // Input rejected by a database check.
    case '22023' || '23514' || '23502' || '22P02' || '22001' || '400':
      return ValidationException(debug);
    case 'PGRST116' || '404':
      return NotFoundException(debug);
    // Statement timeout.
    case '57014':
      return RequestTimeoutException(debug);
    // The table or function does not exist: the database migration has not
    // been applied. This is a server problem, not the user's.
    case 'PGRST202' || 'PGRST205' || '42P01' || '42883':
      return ServerException(debug);
  }
  final status = int.tryParse(code ?? '');
  if (status != null && status >= 500) return ServerException(debug);
  return UnknownAppException(debug);
}

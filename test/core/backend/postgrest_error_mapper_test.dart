import 'dart:async';
import 'dart:io';

import 'package:agriconnect/core/backend/postgrest_error_mapper.dart';
import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

PostgrestException _pg(String code) =>
    PostgrestException(message: 'row data must not leak', code: code);

void main() {
  test('permission and login problems -> UnauthorizedException', () {
    for (final code in ['42501', 'PGRST301', 'PGRST303', '23503', '401']) {
      expect(
        mapDataError(_pg(code)),
        isA<UnauthorizedException>(),
        reason: code,
      );
    }
    expect(
      mapDataError(AuthSessionMissingException()),
      isA<UnauthorizedException>(),
    );
  });

  test('rejected input -> ValidationException', () {
    for (final code in ['22023', '23514', '23502', '22P02', '22001']) {
      expect(mapDataError(_pg(code)), isA<ValidationException>(), reason: code);
    }
  });

  test('missing row -> NotFoundException', () {
    expect(mapDataError(_pg('PGRST116')), isA<NotFoundException>());
  });

  test('schema missing or server errors -> ServerException', () {
    for (final code in ['PGRST202', 'PGRST205', '42P01', '502', '503']) {
      expect(mapDataError(_pg(code)), isA<ServerException>(), reason: code);
    }
  });

  test('network and timeouts', () {
    expect(
      mapDataError(const SocketException('x')),
      isA<NoConnectionException>(),
    );
    expect(
      mapDataError(AuthRetryableFetchException()),
      isA<NoConnectionException>(),
    );
    expect(mapDataError(TimeoutException('x')), isA<RequestTimeoutException>());
    expect(mapDataError(_pg('57014')), isA<RequestTimeoutException>());
  });

  test('anything else -> UnknownAppException without row data', () {
    final mapped = mapDataError(_pg('XX000'));
    expect(mapped, isA<UnknownAppException>());
    expect(mapped.toString(), isNot(contains('row data')));
  });
}

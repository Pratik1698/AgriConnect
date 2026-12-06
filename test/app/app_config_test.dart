import 'package:agriconnect/app/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses known data sources', () {
    expect(DataSource.parse('fake'), DataSource.fake);
    expect(DataSource.parse('remote'), DataSource.remote);
  });

  test('rejects unknown values with a clear error', () {
    expect(() => DataSource.parse('firebase'), throwsArgumentError);
    expect(() => DataSource.parse(''), throwsArgumentError);
    expect(() => DataSource.parse('Fake'), throwsArgumentError);
  });

  test('defaults to fake data when no DATA_SOURCE is given', () {
    expect(AppConfig.dataSource, DataSource.fake);
  });

  group('demo catalogue gate', () {
    test('off by default: no build asks for it unless told to', () {
      expect(AppConfig.demoCatalogRequested, isFalse);
    });

    test('APP_ENV defaults to dev', () {
      expect(AppConfig.environment, AppEnvironment.dev);
    });

    test('allowed only when requested, debug and not production', () {
      for (final requested in [false, true]) {
        for (final isDebug in [false, true]) {
          for (final environment in AppEnvironment.values) {
            expect(
              demoCatalogAllowed(
                requested: requested,
                isDebug: isDebug,
                environment: environment,
              ),
              requested && isDebug && environment == AppEnvironment.dev,
              reason: 'requested=$requested debug=$isDebug env=$environment',
            );
          }
        }
      }
    });
  });
}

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
}

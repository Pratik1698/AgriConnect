/// Where the app gets its data from.
enum DataSource {
  /// In-memory sample data. Used until the backend is chosen.
  fake,

  /// The real backend. Not implemented yet.
  remote;

  /// Parses a build setting value. Unknown values fail immediately with a
  /// clear message instead of silently falling back.
  static DataSource parse(String value) {
    return switch (value) {
      'fake' => DataSource.fake,
      'remote' => DataSource.remote,
      _ => throw ArgumentError.value(
        value,
        'DATA_SOURCE',
        'Must be "fake" or "remote"',
      ),
    };
  }
}

/// Build-time configuration.
///
/// Values come from `--dart-define`, for example:
/// `flutter run --dart-define=DATA_SOURCE=fake`.
/// Never put secrets here: everything in the app can be read by anyone who
/// has the APK.
abstract final class AppConfig {
  static const String _dataSourceValue = String.fromEnvironment(
    'DATA_SOURCE',
    defaultValue: 'fake',
  );

  /// The data source chosen at build time. Defaults to [DataSource.fake].
  static final DataSource dataSource = DataSource.parse(_dataSourceValue);
}

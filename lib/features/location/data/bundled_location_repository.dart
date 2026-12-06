import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/text/localized_text.dart';
import '../domain/admin_area.dart';
import '../domain/location_repository.dart';

/// Reads the place hierarchy shipped inside the app
/// (`assets/locations/locations.json`), so it works offline.
class BundledLocationRepository implements LocationRepository {
  BundledLocationRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static const String assetPath = 'assets/locations/locations.json';

  final AssetBundle _bundle;
  Future<AreaHierarchy>? _loaded;

  /// Parses the file once; later calls reuse the result. A failed load is
  /// not cached, so Retry reads the file again.
  @override
  Future<AreaHierarchy> load() {
    return _loaded ??= _read().catchError((Object error) {
      _loaded = null;
      throw error;
    });
  }

  // The bundle's own cache is skipped: this repository keeps the parsed
  // result instead, so the file text need not stay in memory.
  Future<AreaHierarchy> _read() async =>
      parseLocationData(await _bundle.loadString(assetPath, cache: false));
}

/// The data-file format this app understands.
const int locationDataFormatVersion = 1;

/// Parses the location data file.
///
/// Throws [FormatException] if the file is malformed or has another format
/// version, and [AreaHierarchyException] if the places are inconsistent.
AreaHierarchy parseLocationData(String source) {
  final json = jsonDecode(source);
  if (json is! Map<String, Object?>) {
    throw const FormatException('Location data must be a JSON object');
  }
  if (json['formatVersion'] != locationDataFormatVersion) {
    throw const FormatException('Unsupported location data version');
  }
  final areas = json['areas'];
  if (areas is! List<Object?>) {
    throw const FormatException('Location data has no "areas" list');
  }
  return AreaHierarchy(areas.map(_parseArea));
}

AdminArea _parseArea(Object? entry) {
  if (entry is! Map<String, Object?>) {
    throw const FormatException('Each area must be a JSON object');
  }
  final code = entry['code'];
  final level = entry['level'];
  final parent = entry['parent'];
  final lgdCode = entry['lgdCode'];
  final name = entry['name'];
  if (code is! String ||
      level is! String ||
      (parent != null && parent is! String) ||
      (lgdCode != null && lgdCode is! String) ||
      name is! Map<String, Object?>) {
    throw FormatException('Malformed area', '$code');
  }
  final areaLevel = AreaLevel.values.where((l) => l.name == level).firstOrNull;
  if (areaLevel == null) throw FormatException('Unknown area level', level);
  final en = name['en'];
  final mr = name['mr'];
  if (en is! String || (mr != null && mr is! String)) {
    throw FormatException('Malformed area name', code);
  }
  try {
    return AdminArea(
      code: code,
      level: areaLevel,
      parentCode: parent as String?,
      lgdCode: lgdCode as String?,
      name: LocalizedText(en: en, mr: mr as String?),
    );
  } on ArgumentError catch (error) {
    throw FormatException('Invalid area: ${error.message}', code);
  }
}

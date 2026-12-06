import 'dart:convert';
import 'dart:io';

import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/location/data/bundled_location_repository.dart';
import 'package:agriconnect/features/location/domain/admin_area.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String file) =>
    jsonDecode(File('lib/l10n/$file').readAsStringSync())
        as Map<String, dynamic>;

/// Checks the location data file shipped in the app.
void main() {
  final source = File(BundledLocationRepository.assetPath).readAsStringSync();
  final areas = parseLocationData(source);
  final districts = areas.ofLevel(AreaLevel.district);

  test('the file is listed as an app asset', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('    - assets/locations/'),
    );
  });

  test('is consistent (unique codes, parents present and one level up)', () {
    // parseLocationData already refuses inconsistent data; this states it.
    final raw = jsonDecode(source) as Map<String, dynamic>;
    expect(raw['formatVersion'], locationDataFormatVersion);
    expect(
      (raw['areas'] as List<dynamic>).length,
      1 + districts.length,
      reason: 'only one state and the districts',
    );
  });

  test('Maharashtra is the only state', () {
    final states = areas.ofLevel(AreaLevel.state);
    expect(states.map((a) => a.code), ['maharashtra']);
  });

  test('exactly the five Phase 1 pilot districts, in the Phase 1 order', () {
    expect(
      districts.map((d) => d.code).toList(),
      District.values.map((d) => d.code).toList(),
    );
    for (final district in districts) {
      expect(district.parentCode, 'maharashtra');
    }
  });

  test('district names are the approved Phase 1 names in both languages', () {
    final en = _arb('app_en.arb');
    final mr = _arb('app_mr.arb');
    for (final district in districts) {
      final key =
          'district${district.code[0].toUpperCase()}'
          '${district.code.substring(1)}';
      expect(district.name.en, en[key], reason: key);
      expect(district.name.mr, mr[key], reason: key);
    }
  });

  test('no talukas or villages until verified official data exists', () {
    expect(areas.ofLevel(AreaLevel.taluka), isEmpty);
    expect(areas.ofLevel(AreaLevel.village), isEmpty);
  });

  test('no official LGD codes until verified official data exists', () {
    for (final code in ['maharashtra', ...districts.map((d) => d.code)]) {
      expect(areas.area(code)!.lgdCode, isNull, reason: code);
    }
  });
}

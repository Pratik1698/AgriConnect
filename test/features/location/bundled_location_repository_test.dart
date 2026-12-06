import 'dart:convert';

import 'package:agriconnect/features/location/data/bundled_location_repository.dart';
import 'package:agriconnect/features/location/domain/admin_area.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Serves one text file, and counts reads. Can fail once.
class _TextBundle extends CachingAssetBundle {
  _TextBundle(this.text);

  String text;
  int reads = 0;
  bool failNext = false;

  @override
  Future<ByteData> load(String key) async {
    reads++;
    if (failNext) {
      failNext = false;
      throw FlutterError('Unable to load asset: $key');
    }
    return ByteData.sublistView(utf8.encode(text));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final data = await load(key);
    return utf8.decode(data.buffer.asUint8List());
  }
}

String _file(List<Map<String, Object?>> areas, {Object? version = 1}) =>
    jsonEncode({'formatVersion': version, 'areas': areas});

const _state = {
  'code': 'test-state',
  'level': 'state',
  'name': {'en': 'Test state'},
};
const _district = {
  'code': 'district-a',
  'level': 'district',
  'parent': 'test-state',
  'name': {'en': 'Test district A', 'mr': 'चाचणी जिल्हा अ'},
};

void main() {
  group('parseLocationData', () {
    test('reads places, names and parents', () {
      final areas = parseLocationData(_file([_state, _district]));
      final district = areas.area('district-a')!;
      expect(district.level, AreaLevel.district);
      expect(district.parentCode, 'test-state');
      expect(district.name.resolve('mr'), 'चाचणी जिल्हा अ');
      expect(district.lgdCode, isNull);
    });

    test('a missing Marathi name falls back to English', () {
      final areas = parseLocationData(_file([_state]));
      expect(areas.area('test-state')!.name.resolve('mr'), 'Test state');
    });

    test('reads an official code when present', () {
      final areas = parseLocationData(
        _file([
          {..._state, 'lgdCode': '12'},
        ]),
      );
      expect(areas.area('test-state')!.lgdCode, '12');
    });

    test('rejects malformed files', () {
      for (final source in [
        'not json',
        '[]',
        jsonEncode({'formatVersion': 1}),
        jsonEncode({'formatVersion': 1, 'areas': 'x'}),
        _file([
          {'code': 1, 'level': 'state', 'name': <String, Object?>{}},
        ]),
        _file([
          {..._state, 'level': 'country'},
        ]),
        _file([
          {
            ..._state,
            'name': {'mr': 'फक्त मराठी'},
          },
        ]),
        _file([
          {..._state, 'code': 'Bad Code'},
        ]),
        _file([
          {..._state, 'lgdCode': 12},
        ]),
        _file([
          {..._state, 'parent': 'x'},
        ]),
      ]) {
        expect(
          () => parseLocationData(source),
          throwsFormatException,
          reason: source,
        );
      }
    });

    test('rejects another format version', () {
      expect(
        () => parseLocationData(_file([_state], version: 2)),
        throwsFormatException,
      );
      expect(
        () => parseLocationData(_file([_state], version: null)),
        throwsFormatException,
      );
    });

    test('rejects inconsistent places', () {
      expect(
        () => parseLocationData(_file([_district])),
        throwsA(isA<AreaHierarchyException>()),
      );
      expect(
        () => parseLocationData(_file([_state, _district, _district])),
        throwsA(isA<AreaHierarchyException>()),
      );
    });
  });

  group('BundledLocationRepository', () {
    test('reads the file once', () async {
      final bundle = _TextBundle(_file([_state, _district]));
      final repository = BundledLocationRepository(bundle: bundle);
      final first = await repository.load();
      final second = await repository.load();
      expect(identical(first, second), isTrue);
      expect(bundle.reads, 1);
    });

    test('a failed read is not remembered, so Retry works', () async {
      final bundle = _TextBundle(_file([_state]))..failNext = true;
      final repository = BundledLocationRepository(bundle: bundle);
      await expectLater(repository.load(), throwsA(isA<FlutterError>()));
      final areas = await repository.load();
      expect(areas.area('test-state'), isNotNull);
      expect(bundle.reads, 2);
    });

    test('loads the real file from the app bundle', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final areas = await BundledLocationRepository().load();
      expect(areas.ofLevel(AreaLevel.district), hasLength(5));
    });
  });
}

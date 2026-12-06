import 'package:agriconnect/core/text/localized_text.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/location/domain/admin_area.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/location_fixture.dart';

AdminArea _area(
  String code,
  AreaLevel level, {
  String? parent,
  String? lgdCode,
}) => AdminArea(
  code: code,
  level: level,
  parentCode: parent,
  lgdCode: lgdCode,
  name: LocalizedText(en: code),
);

void main() {
  group('AreaLevel', () {
    test('order and parent levels', () {
      expect(AreaLevel.values, [
        AreaLevel.state,
        AreaLevel.district,
        AreaLevel.taluka,
        AreaLevel.village,
      ]);
      expect(AreaLevel.state.parentLevel, isNull);
      expect(AreaLevel.district.parentLevel, AreaLevel.state);
      expect(AreaLevel.taluka.parentLevel, AreaLevel.district);
      expect(AreaLevel.village.parentLevel, AreaLevel.taluka);
    });
  });

  group('area codes', () {
    test('accepted and rejected forms', () {
      for (final code in ['pune', 'district-a', 'v_12', '9a']) {
        expect(isValidAreaCode(code), isTrue, reason: code);
      }
      for (final code in [
        '',
        'Pune',
        '-pune',
        'pu ne',
        'पुणे',
        'pune/1',
        'a' * (maxAreaCodeLength + 1),
      ]) {
        expect(isValidAreaCode(code), isFalse, reason: code);
      }
    });

    test('the five Phase 1 district codes are valid area codes', () {
      expect(District.values.map((d) => d.code), [
        'sangli',
        'kolhapur',
        'satara',
        'pune',
        'solapur',
      ]);
      for (final district in District.values) {
        expect(isValidAreaCode(district.code), isTrue);
      }
    });
  });

  group('AdminArea', () {
    test('a state has no parent', () {
      expect(_area('s', AreaLevel.state).parentCode, isNull);
      expect(
        () => _area('s', AreaLevel.state, parent: 'x'),
        throwsArgumentError,
      );
    });

    test('every other level needs a well-formed parent that is not itself', () {
      for (final level in [
        AreaLevel.district,
        AreaLevel.taluka,
        AreaLevel.village,
      ]) {
        expect(() => _area('a', level), throwsArgumentError);
        expect(() => _area('a', level, parent: 'Bad'), throwsArgumentError);
        expect(() => _area('a', level, parent: 'a'), throwsArgumentError);
        expect(_area('a', level, parent: 'p').parentCode, 'p');
      }
    });

    test('rejects malformed codes', () {
      expect(() => _area('Pune', AreaLevel.state), throwsArgumentError);
    });

    test('official code is optional and must be digits', () {
      expect(_area('s', AreaLevel.state).lgdCode, isNull);
      expect(_area('s', AreaLevel.state, lgdCode: '27').lgdCode, '27');
      for (final bad in ['', '0', '027', 'x1', '12345678901']) {
        expect(
          () => _area('s', AreaLevel.state, lgdCode: bad),
          throwsArgumentError,
          reason: bad,
        );
      }
    });

    test('value equality', () {
      expect(_area('s', AreaLevel.state), _area('s', AreaLevel.state));
      expect(
        _area('s', AreaLevel.state),
        isNot(_area('s', AreaLevel.state, lgdCode: '1')),
      );
    });
  });

  group('checkAreaHierarchy', () {
    test('the test fixture is consistent', () {
      expect(checkAreaHierarchy(testAreas()), isEmpty);
    });

    test('finds duplicate codes', () {
      final issues = checkAreaHierarchy([
        _area('s', AreaLevel.state),
        _area('d', AreaLevel.district, parent: 's'),
        _area('d', AreaLevel.district, parent: 's'),
      ]);
      expect(issues, [
        const AreaHierarchyIssue('d', AreaHierarchyProblem.duplicateCode),
      ]);
    });

    test('finds duplicate official codes', () {
      final issues = checkAreaHierarchy([
        _area('s', AreaLevel.state, lgdCode: '5'),
        _area('d', AreaLevel.district, parent: 's', lgdCode: '5'),
      ]);
      expect(issues, [
        const AreaHierarchyIssue('d', AreaHierarchyProblem.duplicateLgdCode),
      ]);
    });

    test('finds missing parents', () {
      final issues = checkAreaHierarchy([
        _area('d', AreaLevel.district, parent: 'nowhere'),
      ]);
      expect(issues, [
        const AreaHierarchyIssue('d', AreaHierarchyProblem.missingParent),
      ]);
    });

    test('finds parents at the wrong level', () {
      final issues = checkAreaHierarchy([
        _area('s', AreaLevel.state),
        _area('d', AreaLevel.district, parent: 's'),
        _area('v', AreaLevel.village, parent: 'd'),
        _area('t', AreaLevel.taluka, parent: 's'),
      ]);
      expect(issues, [
        const AreaHierarchyIssue('v', AreaHierarchyProblem.wrongParentLevel),
        const AreaHierarchyIssue('t', AreaHierarchyProblem.wrongParentLevel),
      ]);
    });
  });

  group('AreaHierarchy', () {
    final areas = testHierarchy();

    test('refuses an inconsistent set and lists the problems', () {
      expect(
        () => AreaHierarchy([_area('d', AreaLevel.district, parent: 'x')]),
        throwsA(
          isA<AreaHierarchyException>().having((e) => e.issues, 'issues', [
            const AreaHierarchyIssue('d', AreaHierarchyProblem.missingParent),
          ]),
        ),
      );
    });

    test('looks up places', () {
      expect(areas.area('taluka-a1')?.level, AreaLevel.taluka);
      expect(areas.area('unknown'), isNull);
    });

    test('children keep input order', () {
      expect(areas.children('district-a').map((a) => a.code), [
        'taluka-a1',
        'taluka-a2',
      ]);
      expect(areas.children('taluka-a2'), isEmpty);
      expect(areas.children('unknown'), isEmpty);
    });

    test('places of one level keep input order', () {
      expect(areas.ofLevel(AreaLevel.district).map((a) => a.code), [
        'district-a',
        'district-b',
      ]);
    });

    test('path runs from the state down, inclusive', () {
      expect(areas.pathOf('village-a1x').map((a) => a.code), [
        'test-state',
        'district-a',
        'taluka-a1',
        'village-a1x',
      ]);
      expect(areas.pathOf('test-state').map((a) => a.code), ['test-state']);
      expect(areas.pathOf('unknown'), isEmpty);
    });

    test('isWithin', () {
      expect(areas.isWithin('village-a1x', 'district-a'), isTrue);
      expect(areas.isWithin('village-a1x', 'village-a1x'), isTrue);
      expect(areas.isWithin('district-a', 'village-a1x'), isFalse);
      expect(areas.isWithin('village-a1x', 'district-b'), isFalse);
      expect(areas.isWithin('village-a1x', 'taluka-a2'), isFalse);
      expect(areas.isWithin('unknown', 'unknown'), isTrue);
      expect(areas.isWithin('unknown', 'district-a'), isFalse);
    });

    test('overlaps works in both directions, never across siblings', () {
      expect(areas.overlaps('district-a', 'village-a1y'), isTrue);
      expect(areas.overlaps('village-a1y', 'district-a'), isTrue);
      expect(areas.overlaps('taluka-a1', 'taluka-a2'), isFalse);
      expect(areas.overlaps('district-a', 'district-b'), isFalse);
      expect(areas.overlaps('village-a1x', 'village-a1y'), isFalse);
    });

    test('results cannot be modified', () {
      expect(
        () => areas.children('district-a').add(_area('x', AreaLevel.state)),
        throwsUnsupportedError,
      );
      expect(() => areas.pathOf('district-a').clear(), throwsUnsupportedError);
    });
  });
}

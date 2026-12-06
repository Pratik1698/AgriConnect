import 'package:agriconnect/core/text/localized_text.dart';
import 'package:agriconnect/features/location/domain/admin_area.dart';

/// Made-up places for tests only. They are not real places and must never
/// be used as app data.
///
/// test-state
///   district-a
///     taluka-a1
///       village-a1x
///       village-a1y
///     taluka-a2
///   district-b
List<AdminArea> testAreas() => [
  AdminArea(
    code: 'test-state',
    level: AreaLevel.state,
    name: LocalizedText(en: 'Test state'),
  ),
  AdminArea(
    code: 'district-a',
    level: AreaLevel.district,
    parentCode: 'test-state',
    name: LocalizedText(en: 'Test district A', mr: 'चाचणी जिल्हा अ'),
  ),
  AdminArea(
    code: 'district-b',
    level: AreaLevel.district,
    parentCode: 'test-state',
    name: LocalizedText(en: 'Test district B'),
  ),
  AdminArea(
    code: 'taluka-a1',
    level: AreaLevel.taluka,
    parentCode: 'district-a',
    name: LocalizedText(en: 'Test taluka A1'),
  ),
  AdminArea(
    code: 'taluka-a2',
    level: AreaLevel.taluka,
    parentCode: 'district-a',
    name: LocalizedText(en: 'Test taluka A2'),
  ),
  AdminArea(
    code: 'village-a1x',
    level: AreaLevel.village,
    parentCode: 'taluka-a1',
    name: LocalizedText(en: 'Test village A1X'),
  ),
  AdminArea(
    code: 'village-a1y',
    level: AreaLevel.village,
    parentCode: 'taluka-a1',
    name: LocalizedText(en: 'Test village A1Y'),
  ),
];

AreaHierarchy testHierarchy() => AreaHierarchy(testAreas());

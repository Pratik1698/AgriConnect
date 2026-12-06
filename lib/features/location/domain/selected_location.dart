import 'package:flutter/foundation.dart';

import 'admin_area.dart';

/// The place a farmer has chosen to browse services for.
///
/// A district is required; a taluka and a village are optional, and a
/// village needs its taluka. Talukas and villages are only offered once
/// verified official data is available.
@immutable
final class SelectedLocation {
  /// Throws [ArgumentError] if a code is malformed or a village is given
  /// without its taluka.
  SelectedLocation({
    required this.districtCode,
    this.talukaCode,
    this.villageCode,
  }) {
    _checkCode(districtCode, 'districtCode');
    final taluka = talukaCode;
    if (taluka != null) _checkCode(taluka, 'talukaCode');
    final village = villageCode;
    if (village != null) {
      _checkCode(village, 'villageCode');
      if (taluka == null) {
        throw ArgumentError.value(
          village,
          'villageCode',
          'A village needs its taluka',
        );
      }
    }
  }

  final String districtCode;
  final String? talukaCode;
  final String? villageCode;

  /// The code of the smallest chosen place.
  String get mostSpecificCode => villageCode ?? talukaCode ?? districtCode;

  /// Whether every chosen place exists in [areas] at the right level and
  /// each one lies inside the one above it.
  ///
  /// A saved location that fails this check (for example after a data
  /// update removed a place) must be discarded, not repaired by guessing.
  bool isConsistentWith(AreaHierarchy areas) {
    final district = areas.area(districtCode);
    if (district == null || district.level != AreaLevel.district) {
      return false;
    }
    final taluka = talukaCode;
    if (taluka == null) return true;
    final talukaArea = areas.area(taluka);
    if (talukaArea == null ||
        talukaArea.level != AreaLevel.taluka ||
        talukaArea.parentCode != districtCode) {
      return false;
    }
    final village = villageCode;
    if (village == null) return true;
    final villageArea = areas.area(village);
    return villageArea != null &&
        villageArea.level == AreaLevel.village &&
        villageArea.parentCode == taluka;
  }

  static void _checkCode(String code, String name) {
    if (!isValidAreaCode(code)) {
      throw ArgumentError.value(code, name, 'Malformed area code');
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SelectedLocation &&
      other.districtCode == districtCode &&
      other.talukaCode == talukaCode &&
      other.villageCode == villageCode;

  @override
  int get hashCode => Object.hash(districtCode, talukaCode, villageCode);

  @override
  String toString() =>
      'SelectedLocation($districtCode, $talukaCode, $villageCode)';
}

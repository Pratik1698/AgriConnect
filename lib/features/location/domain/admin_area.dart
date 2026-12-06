import 'package:flutter/foundation.dart';

import '../../../core/text/localized_text.dart';

/// Levels of the official place hierarchy, from the largest to the smallest.
enum AreaLevel {
  state,
  district,
  taluka,
  village;

  /// The level directly above this one, or null for [state].
  AreaLevel? get parentLevel => switch (this) {
    AreaLevel.state => null,
    AreaLevel.district => AreaLevel.state,
    AreaLevel.taluka => AreaLevel.district,
    AreaLevel.village => AreaLevel.taluka,
  };
}

/// Longest allowed area code, in characters.
const int maxAreaCodeLength = 64;

final RegExp _areaCodePattern = RegExp(r'^[a-z0-9][a-z0-9_-]*$');

/// Whether [code] is a well-formed area code: lowercase letters, digits,
/// `_` and `-`, starting with a letter or digit.
///
/// These are the app's own stable codes (the Phase 1 district codes such as
/// `pune`), not official government codes, which are kept in
/// [AdminArea.lgdCode].
bool isValidAreaCode(String code) =>
    code.length <= maxAreaCodeLength && _areaCodePattern.hasMatch(code);

final RegExp _lgdCodePattern = RegExp(r'^[1-9][0-9]{0,9}$');

/// One place in the hierarchy: a state, district, taluka or village.
@immutable
final class AdminArea {
  /// Throws [ArgumentError] if the code, parent or official code is
  /// malformed, or if the parent does not fit the [level] (a state has no
  /// parent; every other level must have one).
  AdminArea({
    required this.code,
    required this.level,
    required this.name,
    this.parentCode,
    this.lgdCode,
  }) {
    if (!isValidAreaCode(code)) {
      throw ArgumentError.value(code, 'code', 'Malformed area code');
    }
    final parent = parentCode;
    if (level == AreaLevel.state) {
      if (parent != null) {
        throw ArgumentError.value(
          parent,
          'parentCode',
          'A state has no parent',
        );
      }
    } else {
      if (parent == null) {
        throw ArgumentError.notNull('parentCode');
      }
      if (!isValidAreaCode(parent)) {
        throw ArgumentError.value(parent, 'parentCode', 'Malformed area code');
      }
      if (parent == code) {
        throw ArgumentError.value(parent, 'parentCode', 'Own parent');
      }
    }
    final lgd = lgdCode;
    if (lgd != null && !_lgdCodePattern.hasMatch(lgd)) {
      throw ArgumentError.value(lgd, 'lgdCode', 'Malformed LGD code');
    }
  }

  /// The app's stable code for this place.
  final String code;

  final AreaLevel level;

  /// The official name. Marathi only where the data supplies it.
  final LocalizedText name;

  /// The code of the place this one belongs to; null only for a state.
  final String? parentCode;

  /// The official Local Government Directory code, or null until verified
  /// official data is available. Never filled in by hand.
  final String? lgdCode;

  @override
  bool operator ==(Object other) =>
      other is AdminArea &&
      other.code == code &&
      other.level == level &&
      other.name == name &&
      other.parentCode == parentCode &&
      other.lgdCode == lgdCode;

  @override
  int get hashCode => Object.hash(code, level, name, parentCode, lgdCode);

  @override
  String toString() => 'AdminArea($code, ${level.name})';
}

/// A problem found while checking a set of places.
@immutable
final class AreaHierarchyIssue {
  const AreaHierarchyIssue(this.code, this.problem);

  /// The code of the place with the problem.
  final String code;

  final AreaHierarchyProblem problem;

  @override
  bool operator ==(Object other) =>
      other is AreaHierarchyIssue &&
      other.code == code &&
      other.problem == problem;

  @override
  int get hashCode => Object.hash(code, problem);

  @override
  String toString() => '$code: ${problem.name}';
}

enum AreaHierarchyProblem {
  /// Two places share the same code.
  duplicateCode,

  /// Two places share the same official code.
  duplicateLgdCode,

  /// The parent code does not belong to any place in the set.
  missingParent,

  /// The parent is not exactly one level up (for example a village directly
  /// under a district).
  wrongParentLevel,
}

/// Thrown when a set of places does not form a consistent hierarchy.
class AreaHierarchyException implements Exception {
  AreaHierarchyException(Iterable<AreaHierarchyIssue> issues)
    : issues = List.unmodifiable(issues);

  final List<AreaHierarchyIssue> issues;

  @override
  String toString() => 'AreaHierarchyException: ${issues.join(', ')}';
}

/// A checked, read-only set of places with lookups up and down the tree.
///
/// The order of the input is kept: [children] and [ofLevel] return places in
/// the order they were supplied.
final class AreaHierarchy {
  AreaHierarchy._(this._byCode, this._children);

  /// Builds the hierarchy. Throws [AreaHierarchyException] listing every
  /// problem found by [checkAreaHierarchy].
  factory AreaHierarchy(Iterable<AdminArea> areas) {
    final list = List<AdminArea>.of(areas);
    final issues = checkAreaHierarchy(list);
    if (issues.isNotEmpty) throw AreaHierarchyException(issues);

    final byCode = {for (final area in list) area.code: area};
    final children = <String, List<AdminArea>>{};
    for (final area in list) {
      final parent = area.parentCode;
      if (parent != null) (children[parent] ??= []).add(area);
    }
    return AreaHierarchy._(
      Map.unmodifiable(byCode),
      Map.unmodifiable({
        for (final entry in children.entries)
          entry.key: List<AdminArea>.unmodifiable(entry.value),
      }),
    );
  }

  final Map<String, AdminArea> _byCode;
  final Map<String, List<AdminArea>> _children;

  /// The place with [code], or null if it is unknown.
  AdminArea? area(String code) => _byCode[code];

  /// The places directly under [code] (empty if none or unknown).
  List<AdminArea> children(String code) => _children[code] ?? const [];

  /// Every place of [level], in input order.
  List<AdminArea> ofLevel(AreaLevel level) =>
      List.unmodifiable(_byCode.values.where((area) => area.level == level));

  /// The places from the top of the tree down to [code], inclusive.
  /// Empty if [code] is unknown.
  List<AdminArea> pathOf(String code) {
    final path = <AdminArea>[];
    AdminArea? current = _byCode[code];
    while (current != null) {
      path.add(current);
      final parent = current.parentCode;
      current = parent == null ? null : _byCode[parent];
    }
    return List.unmodifiable(path.reversed);
  }

  /// Whether [code] is [ancestorCode] or lies inside it. An unknown [code]
  /// is only within itself.
  bool isWithin(String code, String ancestorCode) {
    if (code == ancestorCode) return true;
    return pathOf(code).any((area) => area.code == ancestorCode);
  }

  /// Whether one of the two places contains the other (or they are the
  /// same place). Two separate districts do not overlap.
  bool overlaps(String a, String b) => isWithin(a, b) || isWithin(b, a);
}

/// Checks that [areas] form a consistent hierarchy: unique codes, unique
/// official codes, every parent present and exactly one level up.
///
/// Returns every problem found; an empty list means the set is consistent.
List<AreaHierarchyIssue> checkAreaHierarchy(Iterable<AdminArea> areas) {
  final issues = <AreaHierarchyIssue>[];
  final byCode = <String, AdminArea>{};
  final lgdCodes = <String>{};
  for (final area in areas) {
    if (byCode.containsKey(area.code)) {
      issues.add(
        AreaHierarchyIssue(area.code, AreaHierarchyProblem.duplicateCode),
      );
    } else {
      byCode[area.code] = area;
    }
    final lgd = area.lgdCode;
    if (lgd != null && !lgdCodes.add(lgd)) {
      issues.add(
        AreaHierarchyIssue(area.code, AreaHierarchyProblem.duplicateLgdCode),
      );
    }
  }
  for (final area in byCode.values) {
    final parentCode = area.parentCode;
    if (parentCode == null) continue;
    final parent = byCode[parentCode];
    if (parent == null) {
      issues.add(
        AreaHierarchyIssue(area.code, AreaHierarchyProblem.missingParent),
      );
    } else if (parent.level != area.level.parentLevel) {
      issues.add(
        AreaHierarchyIssue(area.code, AreaHierarchyProblem.wrongParentLevel),
      );
    }
  }
  return issues;
}

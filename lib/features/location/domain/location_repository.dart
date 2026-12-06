import 'admin_area.dart';

/// Source of the official place hierarchy.
///
/// The screens use only this interface, so more districts (or talukas and
/// villages, once verified official data is available) are a data change,
/// not a screen change.
abstract interface class LocationRepository {
  /// Every available place, checked for consistency.
  ///
  /// Throws [AreaHierarchyException] if the data is inconsistent.
  Future<AreaHierarchy> load();
}

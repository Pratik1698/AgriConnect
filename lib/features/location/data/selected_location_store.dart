import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/selected_location.dart';

/// Keeps the farmer's chosen location encrypted on the phone
/// (flutter_secure_storage, keys held by the Android Keystore).
///
/// The location stays on the phone: it is never uploaded. It belongs to the
/// phone rather than to an account, so it is kept after sign-out; the
/// farmer can remove it with "Clear location".
///
/// A damaged or outdated value never crashes the app: it is removed and the
/// farmer is simply asked again.
class SelectedLocationStore {
  SelectedLocationStore({this._storage = const FlutterSecureStorage()});

  static const String storageKey = 'agriconnect.location.selected';

  /// Version of the stored format. A value with another version is
  /// discarded instead of guessed at.
  static const int formatVersion = 1;

  final FlutterSecureStorage _storage;

  /// The saved location, or null if none is saved or the saved value could
  /// not be read (in which case it is removed).
  Future<SelectedLocation?> read() async {
    final String? raw;
    try {
      raw = await _storage.read(key: storageKey);
    } on PlatformException {
      await clear();
      return null;
    }
    if (raw == null) return null;
    final location = decode(raw);
    if (location == null) await clear();
    return location;
  }

  /// Saves [location]. Returns false if the phone refused to store it; the
  /// choice then lasts only until the app is closed.
  Future<bool> write(SelectedLocation location) async {
    try {
      await _storage.write(key: storageKey, value: encode(location));
      return true;
    } on PlatformException {
      await clear();
      return false;
    }
  }

  /// Removes the saved location.
  Future<void> clear() async {
    try {
      await _storage.delete(key: storageKey);
    } on PlatformException {
      // Nothing more can be done; reads will fail and return null.
    }
  }

  /// The stored form of [location].
  static String encode(SelectedLocation location) => jsonEncode({
    'v': formatVersion,
    'district': location.districtCode,
    if (location.talukaCode != null) 'taluka': location.talukaCode,
    if (location.villageCode != null) 'village': location.villageCode,
  });

  /// Reads a stored value; null if it is malformed or has another version.
  static SelectedLocation? decode(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?> || json['v'] != formatVersion) {
        return null;
      }
      final district = json['district'];
      final taluka = json['taluka'];
      final village = json['village'];
      if (district is! String ||
          (taluka != null && taluka is! String) ||
          (village != null && village is! String)) {
        return null;
      }
      return SelectedLocation(
        districtCode: district,
        talukaCode: taluka as String?,
        villageCode: village as String?,
      );
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }
}

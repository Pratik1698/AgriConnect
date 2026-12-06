import 'package:flutter/foundation.dart';

/// What a user can be in AgriConnect. One account can hold both roles.
///
/// Roles are stored in the database and are the only source of truth for
/// what a user may do. Holding the provider role does not mean the provider
/// has been verified.
enum AppRole {
  farmer('farmer'),
  serviceProvider('service_provider');

  const AppRole(this.code);

  /// The value stored in the database.
  final String code;

  /// The role for a database [code], or null for unknown codes (for example
  /// a role added by a newer app version).
  static AppRole? fromCode(String? code) {
    for (final role in values) {
      if (role.code == code) return role;
    }
    return null;
  }
}

/// Districts served in the first launch (Western Maharashtra).
enum District {
  sangli,
  kolhapur,
  satara,
  pune,
  solapur;

  /// The value stored in the database.
  String get code => name;

  static District? fromCode(String? code) {
    for (final district in values) {
      if (district.code == code) return district;
    }
    return null;
  }
}

/// Languages the app supports.
enum AppLanguage {
  en,
  mr;

  /// The value stored in the database and used as the locale code.
  String get code => name;

  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}

/// Longest allowed display name, in characters. Matches the database check.
const int maxDisplayNameLength = 80;

/// The signed-in user's own profile.
///
/// No phone number is stored yet: phone numbers need verification (OTP),
/// which is a separate, undecided step.
@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    this.displayName,
    this.district,
    this.preferredLanguage,
  });

  /// Reads a `profiles` row. Unknown districts or languages count as unset,
  /// so the user is asked again instead of the app crashing.
  factory UserProfile.fromRow(Map<String, dynamic> row) {
    final id = row['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('profile row without id');
    }
    final name = row['display_name'];
    return UserProfile(
      id: id,
      displayName: name is String && name.trim().isNotEmpty ? name : null,
      district: District.fromCode(row['district'] as String?),
      preferredLanguage: AppLanguage.fromCode(
        row['preferred_language'] as String?,
      ),
    );
  }

  final String id;
  final String? displayName;
  final District? district;
  final AppLanguage? preferredLanguage;

  /// Whether onboarding collected everything it needs.
  bool get isComplete =>
      displayName != null && district != null && preferredLanguage != null;

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.id == id &&
      other.displayName == displayName &&
      other.district == district &&
      other.preferredLanguage == preferredLanguage;

  @override
  int get hashCode => Object.hash(id, displayName, district, preferredLanguage);
}

/// Profile details entered by the user.
@immutable
class ProfileDraft {
  const ProfileDraft({
    required this.displayName,
    required this.district,
    required this.preferredLanguage,
  });

  final String displayName;
  final District district;
  final AppLanguage preferredLanguage;
}

/// Problems found in profile input.
enum ProfileInputIssue { nameRequired, nameTooLong }

/// Turns line breaks and other whitespace into single spaces, removes other
/// control characters (the database rejects them) and trims the result.
String normalizeDisplayName(String input) => input
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(_controlCharacters, '')
    .trim();

final RegExp _controlCharacters = RegExp(r'[\u0000-\u001F\u007F-\u009F]');

ProfileInputIssue? validateDisplayName(String? input) {
  final name = normalizeDisplayName(input ?? '');
  if (name.isEmpty) return ProfileInputIssue.nameRequired;
  if (name.runes.length > maxDisplayNameLength) {
    return ProfileInputIssue.nameTooLong;
  }
  return null;
}

/// Everything the app knows about the signed-in user's account.
@immutable
class Account {
  const Account({required this.profile, required this.roles});

  final UserProfile profile;

  /// Roles assigned in the database.
  final Set<AppRole> roles;

  bool get needsProfile => !profile.isComplete;
  bool get needsRole => roles.isEmpty;

  Account copyWith({UserProfile? profile, Set<AppRole>? roles}) {
    return Account(
      profile: profile ?? this.profile,
      roles: roles ?? this.roles,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Account &&
      other.profile == profile &&
      setEquals(other.roles, roles);

  @override
  int get hashCode => Object.hash(profile, Object.hashAllUnordered(roles));
}

/// Picks the mode (role) the app opens in.
///
/// The saved choice is used only if the database still assigns that role.
/// Otherwise farmer comes first, then the remaining roles in [AppRole]
/// order. Returns null when no role is assigned.
AppRole? resolveActiveRole(Set<AppRole> assigned, AppRole? saved) {
  if (assigned.isEmpty) return null;
  if (saved != null && assigned.contains(saved)) return saved;
  if (assigned.contains(AppRole.farmer)) return AppRole.farmer;
  return AppRole.values.firstWhere(assigned.contains);
}

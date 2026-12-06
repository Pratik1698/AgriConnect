import 'account.dart';

/// The signed-in user's profile and roles.
///
/// Every method acts on the user of the current session only; the database
/// enforces this with row-level security. Methods throw an `AppException`
/// on failure.
abstract interface class AccountRepository {
  /// Loads the account, creating an empty profile first if registration was
  /// interrupted before the profile existed. Safe to call repeatedly.
  Future<Account> loadAccount(String userId);

  /// Saves the editable profile fields and returns the stored profile.
  Future<UserProfile> saveProfile(String userId, ProfileDraft draft);

  /// Adds [role] to the user's account and returns all assigned roles.
  /// Adding a role the user already has changes nothing.
  Future<Set<AppRole>> addRole(AppRole role);
}

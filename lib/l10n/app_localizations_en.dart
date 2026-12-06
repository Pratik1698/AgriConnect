// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AgriConnect';

  @override
  String get appTagline => 'Agricultural services near you';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get errorNoConnection =>
      'No internet connection. Check mobile data or Wi-Fi and try again.';

  @override
  String get errorTimeout =>
      'The server is taking too long to respond. Please try again.';

  @override
  String get errorServer =>
      'Something went wrong on our side. Please try again later.';

  @override
  String get errorUnauthorized => 'Please log in again.';

  @override
  String get errorNotFound => 'This information is no longer available.';

  @override
  String get errorValidation => 'Please check the details you entered.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get emptyDefault => 'Nothing to show yet.';

  @override
  String get offlineBanner =>
      'You are offline. Some features will not work until you reconnect.';

  @override
  String get languageSwitchTooltip => 'Change language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMarathi => 'मराठी';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authPasswordRules =>
      'At least 8 characters, with a letter and a number.';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginCreateAccount => 'New to AgriConnect? Create an account';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerButton => 'Create account';

  @override
  String get registerHaveAccount => 'Already have an account? Log in';

  @override
  String get checkEmailTitle => 'Check your email';

  @override
  String checkEmailBody(String email) {
    return 'We sent a confirmation link to $email. Open it, then log in here. If you already have an account, just log in.';
  }

  @override
  String get checkEmailResend => 'Send the email again';

  @override
  String get checkEmailResent => 'Email sent again.';

  @override
  String get backToLogin => 'Back to log in';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotBody =>
      'Enter your account email. We will send you a link to set a new password.';

  @override
  String get forgotButton => 'Send reset link';

  @override
  String forgotSent(String email) {
    return 'If an account exists for $email, a reset link is on its way. Open it on this phone.';
  }

  @override
  String get resetTitle => 'Set a new password';

  @override
  String get resetNewPasswordLabel => 'New password';

  @override
  String get resetButton => 'Save new password';

  @override
  String get resetSuccess =>
      'Your password has been changed. Please log in with your new password.';

  @override
  String get validationEmailRequired => 'Enter your email.';

  @override
  String get validationEmailInvalid => 'Enter a valid email address.';

  @override
  String get validationPasswordRequired => 'Enter your password.';

  @override
  String get validationPasswordWeak =>
      'Use at least 8 characters, including a letter and a number.';

  @override
  String get validationPasswordMismatch => 'The passwords do not match.';

  @override
  String get validationNameRequired => 'Enter your name.';

  @override
  String get validationNameTooLong => 'Use 80 characters or fewer.';

  @override
  String get validationDistrictRequired => 'Choose your district.';

  @override
  String get validationRoleRequired => 'Choose at least one option.';

  @override
  String get authErrorInvalidCredentials =>
      'The email or password is incorrect.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Please confirm your email first. Check your inbox for the link.';

  @override
  String get authErrorEmailInUse =>
      'An account with this email already exists. Please log in.';

  @override
  String get authErrorWeakPassword =>
      'This password is too weak. Please choose a stronger one.';

  @override
  String get authErrorRateLimited =>
      'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get authErrorSamePassword =>
      'Choose a password that is different from your current one.';

  @override
  String get authErrorLinkInvalid =>
      'This link has expired or was already used. Please request a new one.';

  @override
  String get authErrorSignupDisabled =>
      'New accounts cannot be created right now.';

  @override
  String get profileTitle => 'Your details';

  @override
  String get profileIntro => 'Tell us a little about yourself.';

  @override
  String get profileNameLabel => 'Full name';

  @override
  String get profileDistrictLabel => 'District';

  @override
  String get profileLanguageLabel => 'Preferred language';

  @override
  String get profileSaveButton => 'Save and continue';

  @override
  String get profileSaved => 'Details saved.';

  @override
  String get districtSangli => 'Sangli';

  @override
  String get districtKolhapur => 'Kolhapur';

  @override
  String get districtSatara => 'Satara';

  @override
  String get districtPune => 'Pune';

  @override
  String get districtSolapur => 'Solapur';

  @override
  String get roleFarmer => 'Farmer';

  @override
  String get roleServiceProvider => 'Service provider';

  @override
  String get roleFarmerDescription =>
      'Find and book machinery, consultants and drone spraying.';

  @override
  String get roleServiceProviderDescription =>
      'Offer your machinery, advice or drone spraying to farmers.';

  @override
  String get chooseRoleTitle => 'How will you use AgriConnect?';

  @override
  String get chooseRoleIntro =>
      'Choose one or both. You can add the other one later.';

  @override
  String get chooseRoleButton => 'Continue';

  @override
  String get homeFarmerMode => 'Farmer mode';

  @override
  String get homeProviderMode => 'Provider mode';

  @override
  String homeWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get homeFarmerComingSoon => 'Farmer services will appear here soon.';

  @override
  String get homeProviderComingSoon =>
      'Your provider tools will appear here soon.';

  @override
  String switchModeButton(String mode) {
    return 'Switch to $mode';
  }

  @override
  String switchedToMode(String mode) {
    return 'Now using $mode';
  }

  @override
  String get accountTitle => 'Account';

  @override
  String get accountEditProfile => 'Edit details';

  @override
  String get accountRolesTitle => 'Your roles';

  @override
  String get accountActiveMode => 'Active mode';

  @override
  String accountAddRole(String role) {
    return 'Also use AgriConnect as: $role';
  }

  @override
  String accountRoleAdded(String role) {
    return 'Added: $role';
  }

  @override
  String get signOutButton => 'Log out';
}

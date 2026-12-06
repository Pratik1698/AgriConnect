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

  @override
  String get browseLogInButton => 'Log in';

  @override
  String get browseMyHome => 'My home';

  @override
  String get browseServicesHeading => 'Services';

  @override
  String get browseChooseLocationPrompt =>
      'Choose your district to see services near you.';

  @override
  String get categoryMachineryRental => 'Agricultural machinery rental';

  @override
  String get categoryMachineryRentalDescription =>
      'Tractors, rotavators, harvesters and more on rent.';

  @override
  String get categoryConsultants => 'Agricultural consultants';

  @override
  String get categoryConsultantsDescription =>
      'Advice on soil, crops, pests and irrigation.';

  @override
  String get categoryDroneSpraying => 'Drone spraying';

  @override
  String get categoryDroneSprayingDescription => 'Spraying crops using drones.';

  @override
  String get locationTitle => 'Choose your district';

  @override
  String get locationYourDistrict => 'Your district';

  @override
  String get locationChoose => 'Choose location';

  @override
  String get locationChange => 'Change';

  @override
  String get locationDistrictsOnly =>
      'For now you can choose a district. Talukas and villages will be added once official data is available.';

  @override
  String get locationClear => 'Clear location';

  @override
  String get locationCleared => 'Location cleared.';

  @override
  String locationSaved(String place) {
    return 'Location set: $place';
  }

  @override
  String get locationSavedOnPhone => 'Your choice is kept only on this phone.';

  @override
  String get locationSelected => 'Selected';

  @override
  String get locationSuggestionTitle => 'Use the district from your profile?';

  @override
  String locationSuggestionUse(String place) {
    return 'Use $place';
  }

  @override
  String get locationSuggestionOther => 'Choose another';

  @override
  String get listSearchHint => 'Search services';

  @override
  String get listSearchClear => 'Clear search';

  @override
  String get listFiltersButton => 'Filters';

  @override
  String listFiltersButtonCount(String count) {
    return 'Filters ($count)';
  }

  @override
  String get listAllDistricts => 'All districts';

  @override
  String listAreaLabel(String place) {
    return 'Area: $place';
  }

  @override
  String get listNoServicesYet =>
      'No services are listed yet. Please check again later.';

  @override
  String get listNoMatches => 'No services match your search and filters.';

  @override
  String listingServes(String places) {
    return 'Serves: $places';
  }

  @override
  String get demoBadge => 'Demo listing – not a real service';

  @override
  String get demoNotice =>
      'These are sample listings to show how the app works. The services, providers and prices are not real.';

  @override
  String pricePerHour(String amount) {
    return '$amount per hour';
  }

  @override
  String pricePerAcre(String amount) {
    return '$amount per acre';
  }

  @override
  String pricePerDay(String amount) {
    return '$amount per day';
  }

  @override
  String pricePerVisit(String amount) {
    return '$amount per visit';
  }

  @override
  String get priceOnRequest => 'Price decided with the provider';

  @override
  String get priceIllustrative => 'Sample price – not a market rate';

  @override
  String get unitAny => 'Any';

  @override
  String get unitPerHour => 'Per hour';

  @override
  String get unitPerAcre => 'Per acre';

  @override
  String get unitPerDay => 'Per day';

  @override
  String get unitPerVisit => 'Per visit';

  @override
  String get filtersDistrict => 'District';

  @override
  String get filtersPriceUnit => 'Price unit';

  @override
  String get filtersPriceUnitHelp =>
      'Choose a price unit to filter or sort by price. Prices in different units cannot be compared.';

  @override
  String get filtersMinPrice => 'Minimum price (₹)';

  @override
  String get filtersMaxPrice => 'Maximum price (₹)';

  @override
  String get filtersMinAboveMax =>
      'The minimum cannot be more than the maximum.';

  @override
  String get filtersSort => 'Order';

  @override
  String get filtersSortDefault => 'Default order';

  @override
  String get filtersSortPriceLow => 'Lowest price first';

  @override
  String get filtersApply => 'Show results';

  @override
  String get filtersClear => 'Clear filters';

  @override
  String get detailsTitle => 'Service details';

  @override
  String get detailsCategory => 'Category';

  @override
  String get detailsAbout => 'About this service';

  @override
  String get detailsProvider => 'Provider';

  @override
  String get detailsAreas => 'Areas served';

  @override
  String get detailsPrice => 'Price';

  @override
  String get detailsAvailability => 'Availability';

  @override
  String get detailsAvailabilityMissing => 'Availability not provided.';

  @override
  String get detailsVerification => 'Verification';

  @override
  String get detailsNotVerified =>
      'Not verified yet. AgriConnect has not checked this provider.';

  @override
  String get detailsNotFound => 'This service is not available.';

  @override
  String get detailsBackToList => 'Back to services';

  @override
  String get loginContinueBrowsing => 'Continue without logging in';
}

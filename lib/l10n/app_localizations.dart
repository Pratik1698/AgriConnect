import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('mr'),
  ];

  /// Name of the app. Shown in the app bar, the recent-apps screen and on the farmer home.
  ///
  /// In en, this message translates to:
  /// **'AgriConnect'**
  String get appTitle;

  /// Short tagline shown under the app name.
  ///
  /// In en, this message translates to:
  /// **'Agricultural services near you'**
  String get appTagline;

  /// Button label to try a failed action again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Button label to save changes.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Screen-reader label and text shown while content is loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// Error shown when the phone cannot reach the internet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check mobile data or Wi-Fi and try again.'**
  String get errorNoConnection;

  /// Error shown when a request takes too long.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to respond. Please try again.'**
  String get errorTimeout;

  /// Error shown when the server reports an internal problem.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again later.'**
  String get errorServer;

  /// Error shown when the user's login has expired or is not valid.
  ///
  /// In en, this message translates to:
  /// **'Please log in again.'**
  String get errorUnauthorized;

  /// Error shown when requested information no longer exists.
  ///
  /// In en, this message translates to:
  /// **'This information is no longer available.'**
  String get errorNotFound;

  /// Error shown when entered information is not accepted.
  ///
  /// In en, this message translates to:
  /// **'Please check the details you entered.'**
  String get errorValidation;

  /// Generic error shown when the cause is unknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// Default message when a list or screen has no content.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet.'**
  String get emptyDefault;

  /// Banner shown when the phone has no internet connection. Must not suggest that saved or cached data is available.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Some features will not work until you reconnect.'**
  String get offlineBanner;

  /// Tooltip and screen-reader label of the button that switches between English and Marathi.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get languageSwitchTooltip;

  /// Name of the English language, always written in English so English readers can find it.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Name of the Marathi language, always written in Marathi so Marathi readers can find it.
  ///
  /// In en, this message translates to:
  /// **'मराठी'**
  String get languageMarathi;

  /// Label of the email address field on login, registration and password reset screens.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// Label of the password field.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Label of the field where the user types the new password a second time.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPasswordLabel;

  /// Tooltip and screen-reader label of the eye button that makes the password visible.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// Tooltip and screen-reader label of the eye button that hides the password again.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// Helper text under a new-password field explaining the password rules.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters, with a letter and a number.'**
  String get authPasswordRules;

  /// Title of the login screen.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTitle;

  /// Button that logs the user in with email and password.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// Button on the login screen that opens the registration screen.
  ///
  /// In en, this message translates to:
  /// **'New to AgriConnect? Create an account'**
  String get loginCreateAccount;

  /// Button on the login screen that opens the password reset screen.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// Title of the registration screen.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// Button that creates a new account.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerButton;

  /// Button on the registration screen that goes back to the login screen.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get registerHaveAccount;

  /// Title of the screen shown after registration when the email address must be confirmed.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkEmailTitle;

  /// Explains that a confirmation email was sent. Must not reveal whether an account already existed.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to {email}. Open it, then log in here. If you already have an account, just log in.'**
  String checkEmailBody(String email);

  /// Button that sends the confirmation email again.
  ///
  /// In en, this message translates to:
  /// **'Send the email again'**
  String get checkEmailResend;

  /// Message shown after the confirmation email was sent again.
  ///
  /// In en, this message translates to:
  /// **'Email sent again.'**
  String get checkEmailResent;

  /// Button that returns to the login screen.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogin;

  /// Title of the forgot-password screen.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotTitle;

  /// Explanation on the forgot-password screen.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email. We will send you a link to set a new password.'**
  String get forgotBody;

  /// Button that sends the password reset email.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get forgotButton;

  /// Shown after requesting a reset email. Must not reveal whether the account exists.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, a reset link is on its way. Open it on this phone.'**
  String forgotSent(String email);

  /// Title of the screen opened from the password reset email.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get resetTitle;

  /// Label of the new password field.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get resetNewPasswordLabel;

  /// Button that saves the new password.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get resetButton;

  /// Message shown on the login screen after the password was changed and the user was signed out.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed. Please log in with your new password.'**
  String get resetSuccess;

  /// Validation message when the email field is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get validationEmailRequired;

  /// Validation message when the email address is not valid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmailInvalid;

  /// Validation message when the password field is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get validationPasswordRequired;

  /// Validation message when a new password does not meet the rules.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters, including a letter and a number.'**
  String get validationPasswordWeak;

  /// Validation message when the two password fields differ.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get validationPasswordMismatch;

  /// Validation message when the name field is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get validationNameRequired;

  /// Validation message when the name is longer than 80 characters.
  ///
  /// In en, this message translates to:
  /// **'Use 80 characters or fewer.'**
  String get validationNameTooLong;

  /// Validation message when no district is selected.
  ///
  /// In en, this message translates to:
  /// **'Choose your district.'**
  String get validationDistrictRequired;

  /// Message when the user tries to continue without choosing farmer or service provider.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one option.'**
  String get validationRoleRequired;

  /// Error when login fails because the email or password is wrong.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get authErrorInvalidCredentials;

  /// Error when the user tries to log in before confirming the email address.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your email first. Check your inbox for the link.'**
  String get authErrorEmailNotConfirmed;

  /// Error when registering with an email that already has an account.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Please log in.'**
  String get authErrorEmailInUse;

  /// Error when the server rejects a password as too weak.
  ///
  /// In en, this message translates to:
  /// **'This password is too weak. Please choose a stronger one.'**
  String get authErrorWeakPassword;

  /// Error when too many requests or emails were sent in a short time.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get authErrorRateLimited;

  /// Error when the new password equals the old one.
  ///
  /// In en, this message translates to:
  /// **'Choose a password that is different from your current one.'**
  String get authErrorSamePassword;

  /// Error when an email link (confirmation or password reset) cannot be used.
  ///
  /// In en, this message translates to:
  /// **'This link has expired or was already used. Please request a new one.'**
  String get authErrorLinkInvalid;

  /// Error when the server does not accept new registrations.
  ///
  /// In en, this message translates to:
  /// **'New accounts cannot be created right now.'**
  String get authErrorSignupDisabled;

  /// Title of the screen where the user enters or edits profile details.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get profileTitle;

  /// Short introduction on the profile details screen.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about yourself.'**
  String get profileIntro;

  /// Label of the name field.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get profileNameLabel;

  /// Label of the district selector.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get profileDistrictLabel;

  /// Label of the preferred language selector.
  ///
  /// In en, this message translates to:
  /// **'Preferred language'**
  String get profileLanguageLabel;

  /// Button that saves the profile details.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get profileSaveButton;

  /// Message shown after profile details were saved.
  ///
  /// In en, this message translates to:
  /// **'Details saved.'**
  String get profileSaved;

  /// Name of Sangli district, Maharashtra.
  ///
  /// In en, this message translates to:
  /// **'Sangli'**
  String get districtSangli;

  /// Name of Kolhapur district, Maharashtra.
  ///
  /// In en, this message translates to:
  /// **'Kolhapur'**
  String get districtKolhapur;

  /// Name of Satara district, Maharashtra.
  ///
  /// In en, this message translates to:
  /// **'Satara'**
  String get districtSatara;

  /// Name of Pune district, Maharashtra.
  ///
  /// In en, this message translates to:
  /// **'Pune'**
  String get districtPune;

  /// Name of Solapur district, Maharashtra.
  ///
  /// In en, this message translates to:
  /// **'Solapur'**
  String get districtSolapur;

  /// Name of the farmer role.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get roleFarmer;

  /// Name of the service provider role (machinery owner, consultant or drone operator).
  ///
  /// In en, this message translates to:
  /// **'Service provider'**
  String get roleServiceProvider;

  /// Explains what the farmer role is for.
  ///
  /// In en, this message translates to:
  /// **'Find and book machinery, consultants and drone spraying.'**
  String get roleFarmerDescription;

  /// Explains what the service provider role is for.
  ///
  /// In en, this message translates to:
  /// **'Offer your machinery, advice or drone spraying to farmers.'**
  String get roleServiceProviderDescription;

  /// Title of the role selection screen.
  ///
  /// In en, this message translates to:
  /// **'How will you use AgriConnect?'**
  String get chooseRoleTitle;

  /// Explanation on the role selection screen.
  ///
  /// In en, this message translates to:
  /// **'Choose one or both. You can add the other one later.'**
  String get chooseRoleIntro;

  /// Button that saves the chosen roles.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get chooseRoleButton;

  /// Title of the home screen while the farmer role is active.
  ///
  /// In en, this message translates to:
  /// **'Farmer mode'**
  String get homeFarmerMode;

  /// Title of the home screen while the service provider role is active.
  ///
  /// In en, this message translates to:
  /// **'Provider mode'**
  String get homeProviderMode;

  /// Greeting on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String homeWelcome(String name);

  /// Temporary text on the provider home until the tools are built.
  ///
  /// In en, this message translates to:
  /// **'Your provider tools will appear here soon.'**
  String get homeProviderComingSoon;

  /// Button that switches between farmer mode and provider mode. The placeholder is the mode to switch to.
  ///
  /// In en, this message translates to:
  /// **'Switch to {mode}'**
  String switchModeButton(String mode);

  /// Message after switching mode.
  ///
  /// In en, this message translates to:
  /// **'Now using {mode}'**
  String switchedToMode(String mode);

  /// Title of the account screen and tooltip of the account button.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// Button that opens the profile details form.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get accountEditProfile;

  /// Heading above the list of the user's roles.
  ///
  /// In en, this message translates to:
  /// **'Your roles'**
  String get accountRolesTitle;

  /// Heading above the active mode selector.
  ///
  /// In en, this message translates to:
  /// **'Active mode'**
  String get accountActiveMode;

  /// Button that adds the second role to the account.
  ///
  /// In en, this message translates to:
  /// **'Also use AgriConnect as: {role}'**
  String accountAddRole(String role);

  /// Message after a role was added to the account.
  ///
  /// In en, this message translates to:
  /// **'Added: {role}'**
  String accountRoleAdded(String role);

  /// Button that logs the user out.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get signOutButton;

  /// App-bar button on the farmer home that opens the login screen. Browsing works without logging in.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get browseLogInButton;

  /// Tooltip of the app-bar button that returns a signed-in user to their home screen (with the mode switch).
  ///
  /// In en, this message translates to:
  /// **'My home'**
  String get browseMyHome;

  /// Heading above the three service category cards on the farmer home.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get browseServicesHeading;

  /// Shown when no location is chosen yet, on the farmer home and the service list.
  ///
  /// In en, this message translates to:
  /// **'Choose your district to see services near you.'**
  String get browseChooseLocationPrompt;

  /// Name of the machinery rental service category.
  ///
  /// In en, this message translates to:
  /// **'Agricultural machinery rental'**
  String get categoryMachineryRental;

  /// Short description of the machinery rental category, on its card.
  ///
  /// In en, this message translates to:
  /// **'Tractors, rotavators, harvesters and more on rent.'**
  String get categoryMachineryRentalDescription;

  /// Name of the agricultural consultants service category.
  ///
  /// In en, this message translates to:
  /// **'Agricultural consultants'**
  String get categoryConsultants;

  /// Short description of the consultants category, on its card.
  ///
  /// In en, this message translates to:
  /// **'Advice on soil, crops, pests and irrigation.'**
  String get categoryConsultantsDescription;

  /// Name of the drone spraying service category.
  ///
  /// In en, this message translates to:
  /// **'Drone spraying'**
  String get categoryDroneSpraying;

  /// Short description of the drone spraying category, on its card.
  ///
  /// In en, this message translates to:
  /// **'Spraying crops using drones.'**
  String get categoryDroneSprayingDescription;

  /// Title of the location picker screen.
  ///
  /// In en, this message translates to:
  /// **'Choose your district'**
  String get locationTitle;

  /// Label above the chosen district on the farmer home.
  ///
  /// In en, this message translates to:
  /// **'Your district'**
  String get locationYourDistrict;

  /// Shown instead of a district name when no location is chosen yet; opens the location picker.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get locationChoose;

  /// Button that opens the location picker to change the chosen district.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get locationChange;

  /// Note on the location picker explaining why only districts are listed.
  ///
  /// In en, this message translates to:
  /// **'For now you can choose a district. Talukas and villages will be added once official data is available.'**
  String get locationDistrictsOnly;

  /// Button on the location picker that forgets the chosen location on this phone.
  ///
  /// In en, this message translates to:
  /// **'Clear location'**
  String get locationClear;

  /// Message after the chosen location was cleared.
  ///
  /// In en, this message translates to:
  /// **'Location cleared.'**
  String get locationCleared;

  /// Message after a district was chosen.
  ///
  /// In en, this message translates to:
  /// **'Location set: {place}'**
  String locationSaved(String place);

  /// Note on the location picker: the chosen location is never uploaded.
  ///
  /// In en, this message translates to:
  /// **'Your choice is kept only on this phone.'**
  String get locationSavedOnPhone;

  /// Screen-reader label for the currently chosen district in the picker.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get locationSelected;

  /// Suggestion card on the farmer home for a signed-in user who has not chosen a location.
  ///
  /// In en, this message translates to:
  /// **'Use the district from your profile?'**
  String get locationSuggestionTitle;

  /// Button that accepts the suggested district.
  ///
  /// In en, this message translates to:
  /// **'Use {place}'**
  String locationSuggestionUse(String place);

  /// Button that opens the location picker instead of using the suggested district.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get locationSuggestionOther;

  /// Hint in the search box on a service list.
  ///
  /// In en, this message translates to:
  /// **'Search services'**
  String get listSearchHint;

  /// Tooltip of the button that empties the search box.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get listSearchClear;

  /// Button that opens the filters; also the title of the filters sheet.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get listFiltersButton;

  /// Filters button when some filters are active. The count is passed already formatted with Western digits.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String listFiltersButtonCount(String count);

  /// Area shown on a service list when results are not limited to one district; also a filter option.
  ///
  /// In en, this message translates to:
  /// **'All districts'**
  String get listAllDistricts;

  /// Shows which district the service list is limited to.
  ///
  /// In en, this message translates to:
  /// **'Area: {place}'**
  String listAreaLabel(String place);

  /// Shown on a service list when the app has no listings at all yet.
  ///
  /// In en, this message translates to:
  /// **'No services are listed yet. Please check again later.'**
  String get listNoServicesYet;

  /// Shown when listings exist but none match the search, filters or district.
  ///
  /// In en, this message translates to:
  /// **'No services match your search and filters.'**
  String get listNoMatches;

  /// Areas served by a listing, on its card. The places are joined with commas.
  ///
  /// In en, this message translates to:
  /// **'Serves: {places}'**
  String listingServes(String places);

  /// Label on every demo listing (card and details). Must make clear the listing is not real.
  ///
  /// In en, this message translates to:
  /// **'Demo listing – not a real service'**
  String get demoBadge;

  /// Banner on screens that show demo listings.
  ///
  /// In en, this message translates to:
  /// **'These are sample listings to show how the app works. The services, providers and prices are not real.'**
  String get demoNotice;

  /// A price per hour. The amount is passed already formatted, e.g. ₹800.
  ///
  /// In en, this message translates to:
  /// **'{amount} per hour'**
  String pricePerHour(String amount);

  /// A price per acre. The amount is passed already formatted.
  ///
  /// In en, this message translates to:
  /// **'{amount} per acre'**
  String pricePerAcre(String amount);

  /// A price per day. The amount is passed already formatted.
  ///
  /// In en, this message translates to:
  /// **'{amount} per day'**
  String pricePerDay(String amount);

  /// A price per visit. The amount is passed already formatted.
  ///
  /// In en, this message translates to:
  /// **'{amount} per visit'**
  String pricePerVisit(String amount);

  /// Shown instead of an amount when a service has no fixed price.
  ///
  /// In en, this message translates to:
  /// **'Price decided with the provider'**
  String get priceOnRequest;

  /// Shown under every illustrative (demo) price.
  ///
  /// In en, this message translates to:
  /// **'Sample price – not a market rate'**
  String get priceIllustrative;

  /// Price unit filter option: no price unit chosen.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get unitAny;

  /// Price unit filter option.
  ///
  /// In en, this message translates to:
  /// **'Per hour'**
  String get unitPerHour;

  /// Price unit filter option.
  ///
  /// In en, this message translates to:
  /// **'Per acre'**
  String get unitPerAcre;

  /// Price unit filter option.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get unitPerDay;

  /// Price unit filter option.
  ///
  /// In en, this message translates to:
  /// **'Per visit'**
  String get unitPerVisit;

  /// Label of the district filter.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get filtersDistrict;

  /// Label of the price unit filter.
  ///
  /// In en, this message translates to:
  /// **'Price unit'**
  String get filtersPriceUnit;

  /// Help text under the price unit filter.
  ///
  /// In en, this message translates to:
  /// **'Choose a price unit to filter or sort by price. Prices in different units cannot be compared.'**
  String get filtersPriceUnitHelp;

  /// Label of the minimum price field.
  ///
  /// In en, this message translates to:
  /// **'Minimum price (₹)'**
  String get filtersMinPrice;

  /// Label of the maximum price field.
  ///
  /// In en, this message translates to:
  /// **'Maximum price (₹)'**
  String get filtersMaxPrice;

  /// Error when the minimum price is above the maximum price.
  ///
  /// In en, this message translates to:
  /// **'The minimum cannot be more than the maximum.'**
  String get filtersMinAboveMax;

  /// Label of the sort options.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get filtersSort;

  /// Sort option: the catalogue's own order.
  ///
  /// In en, this message translates to:
  /// **'Default order'**
  String get filtersSortDefault;

  /// Sort option: cheapest first (only within one price unit).
  ///
  /// In en, this message translates to:
  /// **'Lowest price first'**
  String get filtersSortPriceLow;

  /// Button that applies the filters.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get filtersApply;

  /// Button that resets every filter (the category and search text stay).
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get filtersClear;

  /// Title of the service details screen.
  ///
  /// In en, this message translates to:
  /// **'Service details'**
  String get detailsTitle;

  /// Heading for the service category on the details screen.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get detailsCategory;

  /// Heading for the service description.
  ///
  /// In en, this message translates to:
  /// **'About this service'**
  String get detailsAbout;

  /// Heading for the provider's name.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get detailsProvider;

  /// Heading for the areas served.
  ///
  /// In en, this message translates to:
  /// **'Areas served'**
  String get detailsAreas;

  /// Heading for the price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get detailsPrice;

  /// Heading for the availability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get detailsAvailability;

  /// Shown when a listing has no availability information.
  ///
  /// In en, this message translates to:
  /// **'Availability not provided.'**
  String get detailsAvailabilityMissing;

  /// Heading for the verification status.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get detailsVerification;

  /// Verification status: no provider is verified yet.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet. AgriConnect has not checked this provider.'**
  String get detailsNotVerified;

  /// Shown when a service does not exist (any more).
  ///
  /// In en, this message translates to:
  /// **'This service is not available.'**
  String get detailsNotFound;

  /// Button on the not-found message that returns to the service list.
  ///
  /// In en, this message translates to:
  /// **'Back to services'**
  String get detailsBackToList;

  /// Button on the login screen that returns to browsing services. Login is optional for browsing.
  ///
  /// In en, this message translates to:
  /// **'Continue without logging in'**
  String get loginContinueBrowsing;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

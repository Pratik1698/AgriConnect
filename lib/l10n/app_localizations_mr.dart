// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'कृषीकनेक्ट';

  @override
  String get appTagline => 'तुमच्या जवळच्या कृषी सेवा';

  @override
  String get commonRetry => 'पुन्हा प्रयत्न करा';

  @override
  String get commonSave => 'जतन करा';

  @override
  String get commonLoading => 'लोड होत आहे…';

  @override
  String get errorNoConnection =>
      'इंटरनेट कनेक्शन नाही. मोबाइल डेटा किंवा वाय-फाय तपासून पुन्हा प्रयत्न करा.';

  @override
  String get errorTimeout =>
      'सर्व्हरकडून प्रतिसाद येण्यास खूप वेळ लागत आहे. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get errorServer =>
      'आमच्या बाजूने काहीतरी चूक झाली. कृपया थोड्या वेळाने पुन्हा प्रयत्न करा.';

  @override
  String get errorUnauthorized => 'कृपया पुन्हा लॉग इन करा.';

  @override
  String get errorNotFound => 'ही माहिती आता उपलब्ध नाही.';

  @override
  String get errorValidation => 'कृपया तुम्ही भरलेली माहिती तपासा.';

  @override
  String get errorUnknown => 'काहीतरी चूक झाली. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get emptyDefault => 'अजून दाखवण्यासाठी काहीही नाही.';

  @override
  String get offlineBanner =>
      'तुम्ही ऑफलाइन आहात. इंटरनेट पुन्हा सुरू होईपर्यंत काही सुविधा चालणार नाहीत.';

  @override
  String get languageSwitchTooltip => 'भाषा बदला';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMarathi => 'मराठी';

  @override
  String get authEmailLabel => 'ईमेल';

  @override
  String get authPasswordLabel => 'पासवर्ड';

  @override
  String get authConfirmPasswordLabel => 'पासवर्ड पुन्हा टाका';

  @override
  String get authShowPassword => 'पासवर्ड दाखवा';

  @override
  String get authHidePassword => 'पासवर्ड लपवा';

  @override
  String get authPasswordRules =>
      'किमान 8 अक्षरे, त्यात एक अक्षर आणि एक अंक असावा.';

  @override
  String get loginTitle => 'लॉग इन';

  @override
  String get loginButton => 'लॉग इन करा';

  @override
  String get loginCreateAccount => 'कृषीकनेक्टवर नवीन आहात? खाते तयार करा';

  @override
  String get loginForgotPassword => 'पासवर्ड विसरलात?';

  @override
  String get registerTitle => 'खाते तयार करा';

  @override
  String get registerButton => 'खाते तयार करा';

  @override
  String get registerHaveAccount => 'आधीच खाते आहे? लॉग इन करा';

  @override
  String get checkEmailTitle => 'तुमचा ईमेल तपासा';

  @override
  String checkEmailBody(String email) {
    return 'आम्ही $email वर पुष्टीकरण लिंक पाठवली आहे. ती उघडा आणि नंतर येथे लॉग इन करा. तुमचे आधीच खाते असल्यास, थेट लॉग इन करा.';
  }

  @override
  String get checkEmailResend => 'ईमेल पुन्हा पाठवा';

  @override
  String get checkEmailResent => 'ईमेल पुन्हा पाठवला.';

  @override
  String get backToLogin => 'लॉग इनवर परत जा';

  @override
  String get forgotTitle => 'पासवर्ड रीसेट करा';

  @override
  String get forgotBody =>
      'तुमच्या खात्याचा ईमेल टाका. नवीन पासवर्ड सेट करण्यासाठी आम्ही लिंक पाठवू.';

  @override
  String get forgotButton => 'रीसेट लिंक पाठवा';

  @override
  String forgotSent(String email) {
    return '$email साठी खाते असल्यास, रीसेट लिंक पाठवली जात आहे. ती याच फोनवर उघडा.';
  }

  @override
  String get resetTitle => 'नवीन पासवर्ड सेट करा';

  @override
  String get resetNewPasswordLabel => 'नवीन पासवर्ड';

  @override
  String get resetButton => 'नवीन पासवर्ड जतन करा';

  @override
  String get resetSuccess =>
      'तुमचा पासवर्ड बदलला आहे. कृपया नवीन पासवर्डने लॉग इन करा.';

  @override
  String get validationEmailRequired => 'तुमचा ईमेल टाका.';

  @override
  String get validationEmailInvalid => 'योग्य ईमेल पत्ता टाका.';

  @override
  String get validationPasswordRequired => 'तुमचा पासवर्ड टाका.';

  @override
  String get validationPasswordWeak =>
      'किमान 8 अक्षरे वापरा, त्यात एक अक्षर आणि एक अंक असावा.';

  @override
  String get validationPasswordMismatch => 'दोन्ही पासवर्ड जुळत नाहीत.';

  @override
  String get validationNameRequired => 'तुमचे नाव टाका.';

  @override
  String get validationNameTooLong => '80 किंवा त्यापेक्षा कमी अक्षरे वापरा.';

  @override
  String get validationDistrictRequired => 'तुमचा जिल्हा निवडा.';

  @override
  String get validationRoleRequired => 'किमान एक पर्याय निवडा.';

  @override
  String get authErrorInvalidCredentials => 'ईमेल किंवा पासवर्ड चुकीचा आहे.';

  @override
  String get authErrorEmailNotConfirmed =>
      'कृपया आधी तुमचा ईमेल पुष्टी करा. लिंकसाठी तुमचा इनबॉक्स तपासा.';

  @override
  String get authErrorEmailInUse =>
      'या ईमेलचे खाते आधीच आहे. कृपया लॉग इन करा.';

  @override
  String get authErrorWeakPassword =>
      'हा पासवर्ड कमकुवत आहे. कृपया अधिक मजबूत पासवर्ड निवडा.';

  @override
  String get authErrorRateLimited =>
      'खूप जास्त प्रयत्न झाले. काही मिनिटे थांबून पुन्हा प्रयत्न करा.';

  @override
  String get authErrorSamePassword =>
      'सध्याच्या पासवर्डपेक्षा वेगळा पासवर्ड निवडा.';

  @override
  String get authErrorLinkInvalid =>
      'ही लिंक कालबाह्य झाली आहे किंवा आधीच वापरली गेली आहे. कृपया नवीन लिंक मागवा.';

  @override
  String get authErrorSignupDisabled => 'सध्या नवीन खाते तयार करता येत नाही.';

  @override
  String get profileTitle => 'तुमची माहिती';

  @override
  String get profileIntro => 'तुमच्याबद्दल थोडी माहिती द्या.';

  @override
  String get profileNameLabel => 'पूर्ण नाव';

  @override
  String get profileDistrictLabel => 'जिल्हा';

  @override
  String get profileLanguageLabel => 'पसंतीची भाषा';

  @override
  String get profileSaveButton => 'जतन करा आणि पुढे जा';

  @override
  String get profileSaved => 'माहिती जतन केली.';

  @override
  String get districtSangli => 'सांगली';

  @override
  String get districtKolhapur => 'कोल्हापूर';

  @override
  String get districtSatara => 'सातारा';

  @override
  String get districtPune => 'पुणे';

  @override
  String get districtSolapur => 'सोलापूर';

  @override
  String get roleFarmer => 'शेतकरी';

  @override
  String get roleServiceProvider => 'सेवा पुरवठादार';

  @override
  String get roleFarmerDescription =>
      'यंत्रसामग्री, सल्लागार आणि ड्रोन फवारणी शोधा आणि बुक करा.';

  @override
  String get roleServiceProviderDescription =>
      'तुमची यंत्रसामग्री, सल्ला किंवा ड्रोन फवारणी सेवा शेतकऱ्यांना द्या.';

  @override
  String get chooseRoleTitle => 'तुम्ही कृषीकनेक्ट कसे वापराल?';

  @override
  String get chooseRoleIntro =>
      'एक किंवा दोन्ही निवडा. दुसरा पर्याय नंतरही जोडता येईल.';

  @override
  String get chooseRoleButton => 'पुढे जा';

  @override
  String get homeFarmerMode => 'शेतकरी मोड';

  @override
  String get homeProviderMode => 'पुरवठादार मोड';

  @override
  String homeWelcome(String name) {
    return 'स्वागत आहे, $name';
  }

  @override
  String get homeProviderComingSoon =>
      'तुमची पुरवठादार साधने लवकरच येथे दिसतील.';

  @override
  String switchModeButton(String mode) {
    return '$mode वर जा';
  }

  @override
  String switchedToMode(String mode) {
    return 'आता वापरत आहात: $mode';
  }

  @override
  String get accountTitle => 'खाते';

  @override
  String get accountEditProfile => 'माहिती बदला';

  @override
  String get accountRolesTitle => 'तुमच्या भूमिका';

  @override
  String get accountActiveMode => 'सक्रिय मोड';

  @override
  String accountAddRole(String role) {
    return 'कृषीकनेक्ट या भूमिकेतही वापरा: $role';
  }

  @override
  String accountRoleAdded(String role) {
    return 'जोडले: $role';
  }

  @override
  String get signOutButton => 'लॉग आउट';

  @override
  String get browseLogInButton => 'लॉग इन';

  @override
  String get browseMyHome => 'माझे मुख्यपृष्ठ';

  @override
  String get browseServicesHeading => 'सेवा';

  @override
  String get browseChooseLocationPrompt =>
      'तुमच्या जवळच्या सेवा पाहण्यासाठी तुमचा जिल्हा निवडा.';

  @override
  String get categoryMachineryRental => 'कृषी यंत्रे भाड्याने';

  @override
  String get categoryMachineryRentalDescription =>
      'ट्रॅक्टर, रोटाव्हेटर, हार्वेस्टर आणि इतर यंत्रे भाड्याने.';

  @override
  String get categoryConsultants => 'कृषी सल्लागार';

  @override
  String get categoryConsultantsDescription =>
      'माती, पिके, कीड आणि सिंचन यांवर सल्ला.';

  @override
  String get categoryDroneSpraying => 'ड्रोन फवारणी';

  @override
  String get categoryDroneSprayingDescription => 'ड्रोनद्वारे पिकांवर फवारणी.';

  @override
  String get locationTitle => 'तुमचा जिल्हा निवडा';

  @override
  String get locationYourDistrict => 'तुमचा जिल्हा';

  @override
  String get locationChoose => 'ठिकाण निवडा';

  @override
  String get locationChange => 'बदला';

  @override
  String get locationDistrictsOnly =>
      'सध्या तुम्ही फक्त जिल्हा निवडू शकता. अधिकृत माहिती उपलब्ध झाल्यावर तालुके आणि गावे जोडली जातील.';

  @override
  String get locationClear => 'निवडलेले ठिकाण काढा';

  @override
  String get locationCleared => 'निवडलेले ठिकाण काढले.';

  @override
  String locationSaved(String place) {
    return 'ठिकाण निवडले: $place';
  }

  @override
  String get locationSavedOnPhone => 'तुमची निवड फक्त या फोनवर ठेवली जाते.';

  @override
  String get locationSelected => 'निवडलेले';

  @override
  String get locationSuggestionTitle =>
      'तुमच्या प्रोफाइलमधील जिल्हा वापरायचा का?';

  @override
  String locationSuggestionUse(String place) {
    return '$place वापरा';
  }

  @override
  String get locationSuggestionOther => 'दुसरा जिल्हा निवडा';

  @override
  String get listSearchHint => 'सेवा शोधा';

  @override
  String get listSearchClear => 'शोध पुसा';

  @override
  String get listFiltersButton => 'फिल्टर';

  @override
  String listFiltersButtonCount(String count) {
    return 'फिल्टर ($count)';
  }

  @override
  String get listAllDistricts => 'सर्व जिल्हे';

  @override
  String listAreaLabel(String place) {
    return 'क्षेत्र: $place';
  }

  @override
  String get listNoServicesYet =>
      'अजून कोणत्याही सेवा नोंदलेल्या नाहीत. कृपया नंतर पुन्हा पहा.';

  @override
  String get listNoMatches =>
      'तुमच्या शोध आणि फिल्टरशी जुळणारी कोणतीही सेवा नाही.';

  @override
  String listingServes(String places) {
    return 'सेवा क्षेत्र: $places';
  }

  @override
  String get demoBadge => 'डेमो माहिती – ही खरी सेवा नाही';

  @override
  String get demoNotice =>
      'ॲप कसे काम करते हे दाखवण्यासाठी ही नमुना माहिती आहे. यातील सेवा, पुरवठादार आणि किमती खऱ्या नाहीत.';

  @override
  String pricePerHour(String amount) {
    return '$amount प्रति तास';
  }

  @override
  String pricePerAcre(String amount) {
    return '$amount प्रति एकर';
  }

  @override
  String pricePerDay(String amount) {
    return '$amount प्रति दिवस';
  }

  @override
  String pricePerVisit(String amount) {
    return '$amount प्रति भेट';
  }

  @override
  String get priceOnRequest => 'किंमत पुरवठादाराशी बोलून ठरेल';

  @override
  String get priceIllustrative => 'नमुना किंमत – बाजारभाव नाही';

  @override
  String get unitAny => 'कोणतेही';

  @override
  String get unitPerHour => 'प्रति तास';

  @override
  String get unitPerAcre => 'प्रति एकर';

  @override
  String get unitPerDay => 'प्रति दिवस';

  @override
  String get unitPerVisit => 'प्रति भेट';

  @override
  String get filtersDistrict => 'जिल्हा';

  @override
  String get filtersPriceUnit => 'किमतीचे एकक';

  @override
  String get filtersPriceUnitHelp =>
      'किमतीनुसार फिल्टर किंवा क्रम लावण्यासाठी किमतीचे एकक निवडा. वेगवेगळ्या एककांच्या किमतींची तुलना करता येत नाही.';

  @override
  String get filtersMinPrice => 'किमान किंमत (₹)';

  @override
  String get filtersMaxPrice => 'कमाल किंमत (₹)';

  @override
  String get filtersMinAboveMax =>
      'किमान किंमत कमाल किमतीपेक्षा जास्त असू शकत नाही.';

  @override
  String get filtersSort => 'क्रम';

  @override
  String get filtersSortDefault => 'नेहमीचा क्रम';

  @override
  String get filtersSortPriceLow => 'कमी किंमत आधी';

  @override
  String get filtersApply => 'निकाल दाखवा';

  @override
  String get filtersClear => 'फिल्टर काढा';

  @override
  String get detailsTitle => 'सेवेची माहिती';

  @override
  String get detailsCategory => 'सेवेचा प्रकार';

  @override
  String get detailsAbout => 'या सेवेबद्दल';

  @override
  String get detailsProvider => 'सेवा पुरवठादार';

  @override
  String get detailsAreas => 'सेवा क्षेत्र';

  @override
  String get detailsPrice => 'किंमत';

  @override
  String get detailsAvailability => 'उपलब्धता';

  @override
  String get detailsAvailabilityMissing => 'उपलब्धतेची माहिती दिलेली नाही.';

  @override
  String get detailsVerification => 'पडताळणी';

  @override
  String get detailsNotVerified =>
      'अजून पडताळणी झालेली नाही. कृषीकनेक्टने या पुरवठादाराची तपासणी केलेली नाही.';

  @override
  String get detailsNotFound => 'ही सेवा उपलब्ध नाही.';

  @override
  String get detailsBackToList => 'सेवांकडे परत जा';

  @override
  String get loginContinueBrowsing => 'लॉग इन न करता पुढे जा';
}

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
  String get homeFarmerComingSoon => 'शेतकरी सेवा लवकरच येथे दिसतील.';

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
}

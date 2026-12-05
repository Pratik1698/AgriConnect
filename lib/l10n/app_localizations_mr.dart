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
}

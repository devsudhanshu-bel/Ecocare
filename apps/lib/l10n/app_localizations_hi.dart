// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'ईकोकेयर';

  @override
  String get dashboard => 'डैशबोर्ड';

  @override
  String get history => 'इतिहास';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get notifications => 'नोटिफिकेशन';

  @override
  String get logout => 'लॉगआउट';

  @override
  String get share => 'शेयर';

  @override
  String get search => 'खोजें';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get todayDetectionRate => 'आज की पहचान दर';

  @override
  String get totalItemsAnalysed => 'कुल विश्लेषित वस्तुएं';

  @override
  String get errorUnknownItems => 'त्रुटि / अज्ञात वस्तुएं';

  @override
  String get monthly => 'मासिक';

  @override
  String get yearly => 'वार्षिक';

  @override
  String get lifetime => 'जीवनकाल';

  @override
  String get general => 'सामान्य';

  @override
  String monthOverMonth(String value) {
    return '$value% पिछले महीने की तुलना में';
  }

  @override
  String get welcomeTitle1 => 'सटीक पहचान';

  @override
  String get welcomeDesc1 =>
      'आधुनिक सर्किट और दुर्लभ पृथ्वी सामग्री की उन्नत एआई-संचालित पहचान।';

  @override
  String get welcomeTitle2 => 'स्मार्ट रिकवरी';

  @override
  String get welcomeDesc2 =>
      'रीयल-टाइम एनालिटिक्स और मटीरियल यील्ड रिपोर्ट के साथ अपने संसाधन निष्कर्षण को अनुकूलित करें।';

  @override
  String get welcomeTitle3 => 'सतत भविष्य';

  @override
  String get welcomeDesc3 =>
      'अपने पारिस्थितिक पदचिह्न को ट्रैक करें और इलेक्ट्रॉनिक्स में एक चक्रीय अर्थव्यवस्था में योगदान दें।';

  @override
  String get alertsAndNotifications => 'अलर्ट और सूचनाएं';

  @override
  String get noAlerts => 'कोई अलर्ट नहीं';

  @override
  String unknownItemsDetected(int count) {
    return 'अज्ञात वस्तुएं मिलीं: $count';
  }

  @override
  String lowConfidenceDetections(int count) {
    return 'कम विश्वास पहचान: $count';
  }

  @override
  String repeatedScansRequired(int count) {
    return 'बार-बार स्कैन की आवश्यकता: $count';
  }

  @override
  String get recentItemsDetected => 'हाल ही में मिली वस्तुएं';

  @override
  String get source => 'स्रोत';

  @override
  String get timestamps => 'समय टिकट';

  @override
  String get noRecentDetections => 'कोई हालिया पहचान नहीं';

  @override
  String get accuracyTrend => 'सटीकता रुझान';

  @override
  String get materialsDetected => 'सामग्री मिली';

  @override
  String get markAllAsRead => 'सभी को पढ़ा हुआ मानें';

  @override
  String get noNotificationsYet => 'अभी तक कोई सूचना नहीं';

  @override
  String get noNotificationsDesc =>
      'जब कुछ महत्वपूर्ण होगा तो हम आपको सूचित करेंगे।';

  @override
  String get detectionHistory => 'पहचान इतिहास';

  @override
  String get searchHint => 'ब्रांड या मॉडल खोजें...';

  @override
  String get all => 'सभी';

  @override
  String get smartphone => 'स्मार्टफोन';

  @override
  String get laptop => 'लैपटॉप';

  @override
  String get tablet => 'टैबलेट';

  @override
  String get anyConfidence => 'कोई भी विश्वास';

  @override
  String get noHistoryFound => 'कोई इतिहास आइटम नहीं मिला';

  @override
  String get clearFilters => 'फ़िल्टर साफ़ करें';

  @override
  String get historyTourDesc =>
      'अपने सभी पिछले डिवाइस पहचान और सामग्री रिकवरी रिपोर्ट यहां एक्सेस करें।';

  @override
  String get notificationsTourDesc =>
      'नई पहचान और सिस्टम स्थिति के बारे में रीयल-टाइम अलर्ट के साथ अपडेट रहें।';

  @override
  String get statsTourDesc =>
      'एक नज़र में अपनी दैनिक पहचान दर और कुल रिकवर की गई सामग्री की निगरानी करें।';

  @override
  String get accountProfile => 'खाता प्रोफ़ाइल';

  @override
  String get editProfile => 'प्रोफ़ाइल संपादित करें';

  @override
  String get changePassword => 'पासवर्ड बदलें';

  @override
  String get welcomeBack => 'वापसी पर स्वागत है';

  @override
  String get signinToContinue => 'अपने खाते में जारी रखने के लिए साइन इन करें';

  @override
  String get emailAddress => 'ईमेल पता';

  @override
  String get password => 'पासवर्ड';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get signin => 'साइन इन करें';

  @override
  String get orContinueWith => 'या इसके साथ जारी रखें';

  @override
  String get google => 'गूगल';

  @override
  String get dontHaveAccount => 'खाता नहीं है? ';

  @override
  String get createAccount => 'खाता बनाएं';

  @override
  String get joinEcoCare =>
      'अपने प्रभाव को ट्रैक करना शुरू करने के लिए ईकोकेयर से जुड़ें';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get alreadyHaveAccount => 'पहले से ही एक खाता है? ';

  @override
  String get language => 'भाषा';

  @override
  String get english => 'अंग्रेज़ी';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get notAuthenticated => 'प्रमाणित नहीं';

  @override
  String get min6Chars => 'कम से कम 6 अक्षर';

  @override
  String get login => 'लॉगिन';

  @override
  String get signup => 'साइन अप करें';

  @override
  String get weekly => 'साप्ताहिक';

  @override
  String get settingsSymbol => 'सेटिंग्स';

  @override
  String get skip => 'छोड़ें';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get next => 'अगला';

  @override
  String get noInternet => 'कोई इंटरनेट कनेक्शन नहीं';

  @override
  String get offline => 'ऑफ़लाइन';

  @override
  String get detectionAccuracyTrend => 'Detection Accuracy Trend';

  @override
  String get noTrendData => 'No trend data yet';

  @override
  String get topDetectedCategories => 'Top Detected Categories';

  @override
  String get noDetectionData => 'No detection data yet';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get noChangesToSave => 'No changes to save';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get enterName => 'Enter your name';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get pickImage => 'Pick Image';

  @override
  String get consistentWithLastPeriod => 'Consistent with last period';

  @override
  String get vsLastPeriod => 'vs last period';

  @override
  String get volumeChange => 'volume change';

  @override
  String get stableVolume => 'Stable volume';

  @override
  String get requiresAttention => 'Requires attention';
}

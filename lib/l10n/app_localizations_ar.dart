// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'حالة الطقس';

  @override
  String get currentLocation => 'موقعي الحالي';

  @override
  String get yourLocation => 'موقعك';

  @override
  String get findingLocation => 'جارٍ تحديد موقعك…';

  @override
  String get fetchingWeather => 'جارٍ تحميل الطقس…';

  @override
  String get refresh => 'تحديث';

  @override
  String get chooseLocation => 'اختيار المكان';

  @override
  String get settings => 'الإعدادات';

  @override
  String get units => 'الوحدات';

  @override
  String get celsius => 'مئوية';

  @override
  String get fahrenheit => 'فهرنهايت';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get feelsLike => 'الإحساس الحراري';

  @override
  String get humidity => 'الرطوبة';

  @override
  String get wind => 'الرياح';

  @override
  String get feelsCooler => 'أبرد';

  @override
  String get feelsWarmer => 'أدفأ';

  @override
  String get feelsSimilar => 'قريبة من الفعلية';

  @override
  String get humidityDry => 'جاف';

  @override
  String get humidityComfortable => 'مريح';

  @override
  String get humidityHumid => 'رطب';

  @override
  String get windCalm => 'هادئة';

  @override
  String get windFromN => 'شمالية';

  @override
  String get windFromNE => 'شمالية شرقية';

  @override
  String get windFromE => 'شرقية';

  @override
  String get windFromSE => 'جنوبية شرقية';

  @override
  String get windFromS => 'جنوبية';

  @override
  String get windFromSW => 'جنوبية غربية';

  @override
  String get windFromW => 'غربية';

  @override
  String get windFromNW => 'شمالية غربية';

  @override
  String speedKmh(int speed) {
    return '$speed كم/س';
  }

  @override
  String speedMph(int speed) {
    return '$speed ميل/س';
  }

  @override
  String get next24Hours => 'الـ 24 ساعة القادمة';

  @override
  String get now => 'الآن';

  @override
  String dailyForecastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'توقعات $count يوم',
      few: 'توقعات $count أيام',
      two: 'توقعات يومين',
      one: 'توقعات يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غداً';

  @override
  String get forecastUnavailable => 'التوقعات غير متاحة حالياً.';

  @override
  String rainChance(int percent) {
    return 'احتمال المطر $percent%';
  }

  @override
  String highTemp(String temp) {
    return 'العظمى $temp';
  }

  @override
  String lowTemp(String temp) {
    return 'الصغرى $temp';
  }

  @override
  String updatedFooter(String time, String source) {
    return 'آخر تحديث $time · البيانات من $source';
  }

  @override
  String get staleData => 'تعذّر التحديث، يتم عرض آخر بيانات محفوظة.';

  @override
  String get locationNeededTitle => 'مطلوب تحديد الموقع';

  @override
  String get locationServiceOff =>
      'خدمة تحديد الموقع متوقفة. يمكن تشغيلها أو البحث عن مدينة.';

  @override
  String get locationDenied =>
      'تم رفض إذن الموقع. يمكن السماح به لعرض الطقس في مكانك، أو البحث عن مدينة.';

  @override
  String get locationBlocked =>
      'إذن الموقع محظور. يمكن السماح به من الإعدادات، أو البحث عن مدينة.';

  @override
  String get locationUnavailable =>
      'تعذّر تحديد موقعك. يمكن إعادة المحاولة أو البحث عن مدينة.';

  @override
  String get noConnectionTitle => 'لا يوجد اتصال';

  @override
  String get networkError =>
      'تعذّر الوصول إلى خدمة الطقس. يرجى التحقق من الاتصال بالإنترنت.';

  @override
  String get timeoutError =>
      'استغرقت خدمة الطقس وقتاً طويلاً للرد. يرجى إعادة المحاولة.';

  @override
  String get apiKeyNeededTitle => 'مطلوب مفتاح API';

  @override
  String get missingApiKey =>
      'لم يتم إدخال مفتاح OpenWeather. يجب إضافته في ملف env.json (التفاصيل في README.md).';

  @override
  String get apiKeyRejectedTitle => 'مفتاح API غير مقبول';

  @override
  String get invalidApiKey =>
      'رفضت خدمة الطقس مفتاح API. المفاتيح الجديدة في OpenWeather قد تحتاج حتى ساعتين لتعمل.';

  @override
  String get loadFailedTitle => 'تعذّر تحميل الطقس';

  @override
  String get rateLimited =>
      'طلبات كثيرة جداً لخدمة الطقس. يرجى الانتظار دقيقة ثم إعادة المحاولة.';

  @override
  String serverError(int code) {
    return 'حدث خطأ في خدمة الطقس (HTTP $code).';
  }

  @override
  String get badResponse => 'أرسلت خدمة الطقس بيانات غير متوقعة.';

  @override
  String get unexpectedTitle => 'حدث خطأ ما';

  @override
  String get unexpectedError => 'حدث خطأ غير متوقع. يرجى إعادة المحاولة.';

  @override
  String get tryAgain => 'إعادة المحاولة';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get searchCity => 'البحث عن مدينة';

  @override
  String get locations => 'الأماكن';

  @override
  String get addCity => 'إضافة مدينة';

  @override
  String removePlace(String name) {
    return 'حذف $name';
  }

  @override
  String placeRemoved(String name) {
    return 'تم حذف $name';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get searchHint => 'البحث عن مدينة';

  @override
  String get searchPrompt => 'يرجى كتابة حرفين على الأقل من اسم المدينة.';

  @override
  String get searchNoResults => 'لم يتم العثور على مدن.';

  @override
  String get searchFailed => 'تعذّر البحث. يرجى التحقق من الاتصال بالإنترنت.';

  @override
  String get clearSearch => 'مسح';

  @override
  String get conditionClearSky => 'سماء صافية';

  @override
  String get conditionMainlyClear => 'صافٍ غالباً';

  @override
  String get conditionPartlyCloudy => 'غائم جزئياً';

  @override
  String get conditionMostlyCloudy => 'غائم غالباً';

  @override
  String get conditionOvercast => 'غائم كلياً';

  @override
  String get conditionFog => 'ضباب';

  @override
  String get conditionRimeFog => 'ضباب متجمد';

  @override
  String get conditionMist => 'شبورة';

  @override
  String get conditionHaze => 'ضبابية';

  @override
  String get conditionSmoke => 'دخان';

  @override
  String get conditionDust => 'غبار';

  @override
  String get conditionSqualls => 'رياح عاصفة';

  @override
  String get conditionTornado => 'إعصار';

  @override
  String get conditionLightDrizzle => 'رذاذ خفيف';

  @override
  String get conditionDrizzle => 'رذاذ';

  @override
  String get conditionHeavyDrizzle => 'رذاذ كثيف';

  @override
  String get conditionFreezingDrizzle => 'رذاذ متجمد';

  @override
  String get conditionLightRain => 'مطر خفيف';

  @override
  String get conditionRain => 'مطر';

  @override
  String get conditionHeavyRain => 'مطر غزير';

  @override
  String get conditionFreezingRain => 'مطر متجمد';

  @override
  String get conditionSleet => 'مطر مع ثلج';

  @override
  String get conditionLightSnow => 'ثلج خفيف';

  @override
  String get conditionSnow => 'ثلج';

  @override
  String get conditionHeavySnow => 'ثلج كثيف';

  @override
  String get conditionSnowGrains => 'حبيبات ثلج';

  @override
  String get conditionLightShowers => 'زخات مطر خفيفة';

  @override
  String get conditionShowers => 'زخات مطر';

  @override
  String get conditionHeavyShowers => 'زخات مطر غزيرة';

  @override
  String get conditionLightSnowShowers => 'زخات ثلج خفيفة';

  @override
  String get conditionSnowShowers => 'زخات ثلج';

  @override
  String get conditionThunderstorm => 'عاصفة رعدية';

  @override
  String get conditionThunderstormHail => 'عاصفة رعدية مع برَد';

  @override
  String get conditionUnknown => 'غير معروف';
}

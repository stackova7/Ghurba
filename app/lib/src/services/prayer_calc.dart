import 'package:adhan/adhan.dart';

/// منطق حساب المواقيت الخالص — يعمل في الواجهة وفي مهام الخلفية.
/// (تُستبعد طريقتا طهران والجعفرية عمداً — التطبيق لأهل السنة)
const Map<String, String> kSunniMethods = {
  'umm_al_qura': 'أم القرى (السعودية)',
  'muslim_world_league': 'رابطة العالم الإسلامي',
  'egyptian': 'الهيئة المصرية العامة للمساحة',
  'karachi': 'جامعة العلوم الإسلامية — كراتشي',
  'dubai': 'الإمارات (دبي)',
  'kuwait': 'الكويت',
  'qatar': 'قطر',
  'singapore': 'سنغافورة',
  'turkey': 'رئاسة الشؤون الدينية — تركيا',
  'moon_sighting_committee': 'لجنة رؤية الهلال',
  'north_america': 'أمريكا الشمالية (ISNA)',
};

const Map<Prayer, String> kPrayerNames = {
  Prayer.fajr: 'الفجر',
  Prayer.sunrise: 'الشروق',
  Prayer.dhuhr: 'الظهر',
  Prayer.asr: 'العصر',
  Prayer.maghrib: 'المغرب',
  Prayer.isha: 'العشاء',
};

/// الصلوات القابلة للضبط اليدوي (± دقائق) بترتيب العرض.
const List<(String key, String name)> kAdjustablePrayers = [
  ('fajr', 'الفجر'),
  ('sunrise', 'الشروق'),
  ('dhuhr', 'الظهر'),
  ('asr', 'العصر'),
  ('maghrib', 'المغرب'),
  ('isha', 'العشاء'),
];

/// قواعد التعامل مع الفجر والعشاء في المناطق ذات خطوط العرض العالية
/// (حيث لا يغيب الشفق تماماً صيفاً).
const Map<String, String> kHighLatRules = {
  'auto': 'تلقائي (حسب موقعك)',
  'middle_of_night': 'منتصف الليل',
  'seventh_of_night': 'سُبع الليل',
  'twilight_angle': 'زاوية الشفق',
};

/// يحوّل مفتاح القاعدة إلى قيمة الحزمة — «تلقائي» يتبع التوصية المعتمدة:
/// خطوط العرض فوق 48° تستخدم سُبع الليل، وما دونها منتصف الليل.
HighLatitudeRule highLatRuleFromKey(String key, {double? lat}) {
  switch (key) {
    case 'middle_of_night':
      return HighLatitudeRule.middle_of_the_night;
    case 'seventh_of_night':
      return HighLatitudeRule.seventh_of_the_night;
    case 'twilight_angle':
      return HighLatitudeRule.twilight_angle;
    case 'auto':
    default:
      return (lat != null && lat.abs() > 48)
          ? HighLatitudeRule.seventh_of_the_night
          : HighLatitudeRule.middle_of_the_night;
  }
}

CalculationMethod calcMethodFromKey(String key) {
  switch (key) {
    case 'muslim_world_league':
      return CalculationMethod.muslim_world_league;
    case 'egyptian':
      return CalculationMethod.egyptian;
    case 'karachi':
      return CalculationMethod.karachi;
    case 'dubai':
      return CalculationMethod.dubai;
    case 'kuwait':
      return CalculationMethod.kuwait;
    case 'qatar':
      return CalculationMethod.qatar;
    case 'singapore':
      return CalculationMethod.singapore;
    case 'turkey':
      return CalculationMethod.turkey;
    case 'moon_sighting_committee':
      return CalculationMethod.moon_sighting_committee;
    case 'north_america':
      return CalculationMethod.north_america;
    case 'umm_al_qura':
    default:
      return CalculationMethod.umm_al_qura;
  }
}

CalculationParameters buildCalcParams(
  String methodKey,
  String madhabKey, {
  Map<String, int>? adjustments,
  String highLatRule = 'auto',
  double? lat,
}) {
  final params = calcMethodFromKey(methodKey).getParameters();
  params.madhab = madhabKey == 'hanafi' ? Madhab.hanafi : Madhab.shafi;
  params.highLatitudeRule = highLatRuleFromKey(highLatRule, lat: lat);
  if (adjustments != null) {
    params.adjustments
      ..fajr = adjustments['fajr'] ?? 0
      ..sunrise = adjustments['sunrise'] ?? 0
      ..dhuhr = adjustments['dhuhr'] ?? 0
      ..asr = adjustments['asr'] ?? 0
      ..maghrib = adjustments['maghrib'] ?? 0
      ..isha = adjustments['isha'] ?? 0;
  }
  return params;
}

/// مدن جاهزة للاختيار اليدوي (لمن لا يفعّل GPS) — العراق أولاً ثم الحرمان.
class CityPreset {
  final String name;
  final double lat;
  final double lng;
  final String method; // طريقة الحساب المناسبة للبلد

  const CityPreset(this.name, this.lat, this.lng, this.method);
}

const List<CityPreset> kCityPresets = [
  // العراق — رابطة العالم الإسلامي هي الأنسب والأكثر استخداماً
  CityPreset('الفلوجة', 33.3538, 43.7866, 'muslim_world_league'),
  CityPreset('بغداد', 33.3152, 44.3661, 'muslim_world_league'),
  CityPreset('الرمادي', 33.4258, 43.2992, 'muslim_world_league'),
  CityPreset('الموصل', 36.3400, 43.1300, 'muslim_world_league'),
  CityPreset('البصرة', 30.5081, 47.7835, 'muslim_world_league'),
  CityPreset('كركوك', 35.4667, 44.3167, 'muslim_world_league'),
  CityPreset('أربيل', 36.1900, 44.0100, 'muslim_world_league'),
  CityPreset('سامراء', 34.1959, 43.8857, 'muslim_world_league'),
  CityPreset('تكريت', 34.6100, 43.6800, 'muslim_world_league'),
  // الحرمان
  CityPreset('مكة المكرمة', 21.4225, 39.8262, 'umm_al_qura'),
  CityPreset('المدينة المنورة', 24.4672, 39.6111, 'umm_al_qura'),
];

/// الصلاة القادمة الآن — مع تجاوز منتصف الليل لفجر الغد.
(Prayer, DateTime) computeNextPrayer(
    Coordinates coords, CalculationParameters params) {
  final today = PrayerTimes.today(coords, params);
  var next = today.nextPrayer();
  DateTime? time = next == Prayer.none ? null : today.timeForPrayer(next);
  if (time == null) {
    final tomorrow = PrayerTimes(
      coords,
      DateComponents.from(DateTime.now().add(const Duration(days: 1))),
      params,
    );
    return (Prayer.fajr, tomorrow.fajr);
  }
  return (next, time);
}

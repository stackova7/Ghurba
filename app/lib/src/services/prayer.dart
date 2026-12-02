import 'package:adhan/adhan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/muezzins.dart';
import '../prefs.dart';
import 'notifications.dart';
import 'prayer_calc.dart';
import 'widget_service.dart';

export 'prayer_calc.dart'
    show
        kSunniMethods,
        kPrayerNames,
        kCityPresets,
        CityPreset,
        kAdjustablePrayers,
        kHighLatRules;

class PrayerInfo {
  final PrayerTimes today;
  final Prayer nextPrayer;
  final DateTime nextTime;
  final Coordinates coords;
  final bool usedFallback;

  const PrayerInfo({
    required this.today,
    required this.nextPrayer,
    required this.nextTime,
    required this.coords,
    required this.usedFallback,
  });

  String get nextPrayerName => 'صلاة ${kPrayerNames[nextPrayer] ?? ''}';

  /// أوقات اليوم الخمسة + الشروق بترتيب العرض.
  List<(String, DateTime)> get allTimes => [
        ('الفجر', today.fajr),
        ('الشروق', today.sunrise),
        ('الظهر', today.dhuhr),
        ('العصر', today.asr),
        ('المغرب', today.maghrib),
        ('العشاء', today.isha),
      ];
}

/// إحداثيات مكة المكرمة — الاحتياطي عند رفض إذن الموقع.
const _fallbackLat = 21.4225;
const _fallbackLng = 39.8262;

Future<(double, double, bool)> _resolveLocation(AppPrefs prefs) async {
  // مدينة مختارة يدوياً لها الأولوية على GPS (لمن يعطّل الموقع).
  if (prefs.cityName.isNotEmpty) {
    final lat = prefs.lat;
    final lng = prefs.lng;
    if (lat != null && lng != null) return (lat, lng, false);
  }
  try {
    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (serviceOn) {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          await prefs.setCoords(last.latitude, last.longitude);
          return (last.latitude, last.longitude, false);
        }
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 10),
          ),
        );
        await prefs.setCoords(pos.latitude, pos.longitude);
        return (pos.latitude, pos.longitude, false);
      }
    }
  } catch (_) {
    // نقع في الاحتياطي أدناه.
  }
  // إحداثيات محفوظة سابقاً أفضل من الافتراضي.
  final savedLat = prefs.lat;
  final savedLng = prefs.lng;
  if (savedLat != null && savedLng != null) {
    return (savedLat, savedLng, false);
  }
  return (_fallbackLat, _fallbackLng, true);
}

class PrayerSettings {
  final String method;
  final String madhab;
  final Map<String, int> adjustments;
  final String highLatRule;
  const PrayerSettings(
      this.method, this.madhab, this.adjustments, this.highLatRule);
}

class PrayerSettingsNotifier extends Notifier<PrayerSettings> {
  @override
  PrayerSettings build() {
    final p = ref.read(appPrefsProvider);
    return PrayerSettings(
        p.calcMethod, p.madhab, p.prayerAdjustments, p.highLatRule);
  }

  PrayerSettings _fromPrefs() {
    final p = ref.read(appPrefsProvider);
    return PrayerSettings(
        p.calcMethod, p.madhab, p.prayerAdjustments, p.highLatRule);
  }

  void setMethod(String m) {
    ref.read(appPrefsProvider).setCalcMethod(m);
    state = _fromPrefs();
  }

  void setMadhab(String m) {
    ref.read(appPrefsProvider).setMadhab(m);
    state = _fromPrefs();
  }

  void setAdjustment(String key, int minutes) {
    ref.read(appPrefsProvider).setPrayerAdjustment(key, minutes);
    state = _fromPrefs();
  }

  /// زيادة/إنقاص نسبي — يقرأ القيمة المحفوظة الحالية فيتراكم النقر السريع بصحّة.
  void adjustBy(String key, int delta) {
    final p = ref.read(appPrefsProvider);
    final next = (p.prayerAdjustment(key) + delta).clamp(-59, 59);
    p.setPrayerAdjustment(key, next);
    state = _fromPrefs();
  }

  void setHighLatRule(String rule) {
    ref.read(appPrefsProvider).setHighLatRule(rule);
    state = _fromPrefs();
  }
}

final prayerSettingsProvider =
    NotifierProvider<PrayerSettingsNotifier, PrayerSettings>(
        PrayerSettingsNotifier.new);

final prayerInfoProvider = FutureProvider<PrayerInfo>((ref) async {
  final prefs = ref.read(appPrefsProvider);
  final settings = ref.watch(prayerSettingsProvider);

  // مهلة قصوى — لا تبقى البطاقة عالقة لو تأخر حوار إذن الموقع.
  final (lat, lng, fallback) = await _resolveLocation(prefs).timeout(
    const Duration(seconds: 20),
    onTimeout: () {
      final savedLat = prefs.lat;
      final savedLng = prefs.lng;
      if (savedLat != null && savedLng != null) {
        return (savedLat, savedLng, false);
      }
      return (_fallbackLat, _fallbackLng, true);
    },
  );
  final coords = Coordinates(lat, lng);
  final params = buildCalcParams(
    settings.method,
    settings.madhab,
    adjustments: settings.adjustments,
    highLatRule: settings.highLatRule,
    lat: lat,
  );

  final today = PrayerTimes.today(coords, params);
  var next = today.nextPrayer();
  DateTime? nextTime =
      next == Prayer.none ? null : today.timeForPrayer(next);

  if (nextTime == null) {
    // بعد العشاء: الصلاة القادمة فجر الغد.
    final tomorrow = PrayerTimes(
      coords,
      DateComponents.from(DateTime.now().add(const Duration(days: 1))),
      params,
    );
    next = Prayer.fajr;
    nextTime = tomorrow.fajr;
  }

  // إعادة جدولة تنبيهات الأذان للأسبوع القادم (دون انتظار).
  if (ref.read(prayerAlertsProvider)) {
    AdhanNotifications.scheduleWeek(
      coords: coords,
      params: params,
      fullAdhanSound: ref.read(adhanSoundProvider),
      muezzin: muezzinByKey(ref.read(muezzinProvider)),
      adhkarReminders: ref.read(adhkarRemindersProvider),
      prePrayer: ref.read(prePrayerProvider),
      fastingReminders: ref.read(fastingRemindersProvider),
      khatmahActive: prefs.khatmahDays != null,
    );
  }

  final info = PrayerInfo(
    today: today,
    nextPrayer: next,
    nextTime: nextTime,
    coords: coords,
    usedFallback: fallback,
  );

  // تحديث ويدجت الشاشة الرئيسية (دون انتظار).
  updateHomeWidget(info);

  return info;
});

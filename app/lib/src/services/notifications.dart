import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../data/muezzins.dart';
import 'crash_log.dart';
import 'prayer_calc.dart';
import 'widget_service.dart';

/// مشغّل مستقل للأذان الكامل عند لمس إشعار الصلاة (خارج مشغّل التطبيق).
final AudioPlayer _adhanPlayer = AudioPlayer();

@pragma('vm:entry-point')
void _onNotificationTap(NotificationResponse response) {
  final payload = response.payload;
  if (payload != null && payload.startsWith('play_adhan:')) {
    final asset = payload.substring('play_adhan:'.length);
    _adhanPlayer
        .setAsset(asset)
        .then((_) => _adhanPlayer.play())
        .catchError((_) {});
  }
}

/// تنبيهات الأذان — إشعارات محلية مجدولة تعمل حتى والتطبيق مغلق.
/// تُجدول الصلوات الخمس لسبعة أيام قادمة ويُعاد بناؤها عند كل فتح للتطبيق.
class AdhanNotifications {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _inited = false;

  /// تفاصيل إشعار الأذان لمؤذن معيّن — قناة مستقلة لكل مؤذن
  /// (خصائص القناة لا تتغير بعد إنشائها، فقناة لكل صوت).
  static NotificationDetails _adhanDetails(Muezzin m) => NotificationDetails(
        android: AndroidNotificationDetails(
          m.channelId,
          'أذان ${m.name}',
          channelDescription: 'إشعار بصوت أذان ${m.name} عند دخول وقت الصلاة',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          sound: RawResourceAndroidNotificationSound(m.rawSound),
          playSound: true,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      );

  static const _simpleDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'adhan_simple_v2',
      'تنبيهات الأذان (صوت قصير)',
      channelDescription: 'إشعار بصوت قصير عند دخول وقت الصلاة',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
    ),
  );

  /// معاينة/تجربة أذان مؤذن — تشغيل الأذان الكامل داخل التطبيق فوراً.
  static Future<void> previewAdhan(Muezzin m) async {
    try {
      await _adhanPlayer.setAsset(m.fullAsset);
      await _adhanPlayer.play();
    } catch (e, st) {
      await CrashLog.record('previewAdhan ${m.key}: $e', st);
    }
  }

  /// تجربة فورية لإشعار الأذان — للتأكد أن القناة والصوت يعملان على الجهاز.
  static Future<void> testAdhan(Muezzin m, {bool fullSound = true}) async {
    await init();
    try {
      await _plugin.show(
        id: 9999,
        title: '🕌 تجربة أذان ${m.name}',
        body: fullSound
            ? 'صوت الأذان يعمل ✓ (إشعار قصير + التطبيق يشغّل الأذان كاملاً)'
            : 'تجربة التنبيه بالصوت القصير ✓',
        notificationDetails:
            fullSound ? _adhanDetails(m) : _simpleDetails,
        payload: 'play_adhan:${m.fullAsset}',
      );
    } catch (e, st) {
      await CrashLog.record('testAdhan notif ${m.key}: $e', st);
    }
    // ضمان مسموع فوري: تشغيل الأذان الكامل داخل التطبيق أثناء التجربة.
    if (fullSound) await previewAdhan(m);
  }

  /// إيقاف الأذان الجاري.
  static Future<void> stopAdhan() async {
    try {
      await _adhanPlayer.stop();
    } catch (_) {}
  }

  static Future<void> init() async {
    if (_inited || kIsWeb) return;
    tz.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name.identifier));
    } catch (_) {
      // نبقى على المنطقة الافتراضية (UTC) — TZDateTime.from يتعامل مع التحويل.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
    _inited = true;
  }

  static Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      // إذن التنبيه الدقيق (أندرويد 12+) — نطلبه مرة واحدة فقط إن لم يكن ممنوحاً.
      try {
        final canExact =
            await android.canScheduleExactNotifications() ?? false;
        if (!canExact) {
          await android.requestExactAlarmsPermission();
        }
      } catch (_) {}
      return granted ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final granted =
          await ios.requestPermissions(alert: true, badge: true, sound: true);
      return granted ?? false;
    }
    return false;
  }

  static Future<void> cancelAll() async {
    if (kIsWeb) return;
    await init();
    await _plugin.cancelAll();
  }

  static const Map<String, String> _bodies = {
    'الفجر': 'الصلاة خير من النوم — حان وقت صلاة الفجر',
    'الظهر': 'حيّ على الصلاة — حان وقت صلاة الظهر',
    'العصر': 'حافظوا على الصلوات والصلاة الوسطى — حان وقت العصر',
    'المغرب': 'حيّ على الفلاح — حان وقت صلاة المغرب',
    'العشاء': 'ختام يومك بالصلاة — حان وقت صلاة العشاء',
  };

  /// إعادة الجدولة الكاملة من التفضيلات مباشرة — تُستدعى من مهمة الخلفية
  /// الدورية حتى لا تنقطع التنبيهات لو لم يُفتح التطبيق أسبوعاً.
  static Future<void> rescheduleFromPrefs() async {
    final p = await SharedPreferences.getInstance();
    if (!(p.getBool('prayerAlertsOn') ?? true)) return;

    final lat = p.getDouble('lat') ?? 21.4225;
    final lng = p.getDouble('lng') ?? 39.8262;
    final coords = Coordinates(lat, lng);
    final params = buildCalcParams(
      p.getString('calcMethod') ?? 'umm_al_qura',
      p.getString('madhab') ?? 'shafi',
      adjustments: {
        for (final k in ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'])
          k: p.getInt('adj_$k') ?? 0,
      },
      highLatRule: p.getString('highLatRule') ?? 'auto',
      lat: lat,
    );

    await scheduleWeek(
      coords: coords,
      params: params,
      fullAdhanSound: p.getBool('adhanSoundOn') ?? true,
      muezzin: muezzinByKey(p.getString('muezzin') ?? 'afasy'),
      adhkarReminders: p.getBool('adhkarRemindersOn') ?? true,
      prePrayer: p.getBool('prePrayerOn') ?? true,
      fastingReminders: p.getBool('fastingRemindersOn') ?? true,
      khatmahActive: (p.getInt('khatmahDays') ?? 0) > 0,
    );

    // تحديث الويدجت بالصلاة القادمة أيضاً.
    final (next, time) = computeNextPrayer(coords, params);
    await updateHomeWidgetRaw(
        'صلاة ${kPrayerNames[next] ?? ''}', time);
  }

  /// عنوان تذكير الصيام لغدٍ معيّن (null = لا مناسبة).
  static String? _fastingTitle(DateTime tomorrow) {
    HijriCalendar.setLocal('ar');
    final h = HijriCalendar.fromDate(tomorrow);
    if (h.hMonth == 1 && h.hDay == 9) {
      return 'غداً تاسوعاء 🌙 يُسن صيامه مع عاشوراء';
    }
    if (h.hMonth == 1 && h.hDay == 10) {
      return 'غداً عاشوراء 🌙 صيامه يكفّر سنة ماضية';
    }
    if (h.hMonth == 12 && h.hDay == 9) {
      return 'غداً يوم عرفة 🕋 صيامه يكفّر سنتين (لغير الحاج)';
    }
    // لا صيام تطوع في العيدين وأيام التشريق.
    if ((h.hMonth == 10 && h.hDay == 1) ||
        (h.hMonth == 12 && h.hDay >= 10 && h.hDay <= 13)) {
      return null;
    }
    if (h.hDay >= 13 && h.hDay <= 15) {
      return 'غداً من الأيام البيض 🌕 سنة الصيام';
    }
    if (tomorrow.weekday == DateTime.monday) {
      return 'غداً الاثنين — سنة صيامه، تُعرض فيه الأعمال';
    }
    if (tomorrow.weekday == DateTime.thursday) {
      return 'غداً الخميس — سنة صيامه، تُعرض فيه الأعمال';
    }
    return null;
  }

  /// جدولة الصلوات الخمس للأيام السبعة القادمة،
  /// مع تذكيرات الأذكار وقبل الصلاة والصيام وورد الختمة.
  static Future<void> scheduleWeek({
    required Coordinates coords,
    required CalculationParameters params,
    bool fullAdhanSound = true,
    Muezzin? muezzin,
    bool adhkarReminders = true,
    bool prePrayer = true,
    bool fastingReminders = true,
    bool khatmahActive = false,
  }) async {
    if (kIsWeb) return;
    await init();
    await _plugin.cancelAll();
    final selected = muezzin ?? kMuezzins.first;
    final details =
        fullAdhanSound ? _adhanDetails(selected) : _simpleDetails;
    final adhanPayload = 'play_adhan:${selected.fullAsset}';

    Future<void> scheduleSimple(
        int id, String title, String body, DateTime time) async {
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tz.TZDateTime.from(time, tz.local),
          notificationDetails: _simpleDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (_) {}
    }

    final now = DateTime.now();
    var id = 1;
    for (var day = 0; day < 7; day++) {
      final date = now.add(Duration(days: day));
      final times = PrayerTimes(coords, DateComponents.from(date), params);
      final prayers = <String, DateTime>{
        'الفجر': times.fajr,
        'الظهر': times.dhuhr,
        'العصر': times.asr,
        'المغرب': times.maghrib,
        'العشاء': times.isha,
      };
      // تذكير الأذكار — يتبع مواقيت اليوم الفعلية
      if (adhkarReminders) {
        final morning = times.fajr.add(const Duration(minutes: 30));
        if (morning.isAfter(now)) {
          await scheduleSimple(id++, '☀️ أذكار الصباح',
              'ابدأ يومك بذكر الله — حصنك اليومي', morning);
        }
        final evening = times.asr.add(const Duration(minutes: 45));
        if (evening.isAfter(now)) {
          await scheduleSimple(id++, '🌙 أذكار المساء',
              'اختم نهارك بذكر الله وطمأنينة القلب', evening);
        }
      }

      // تنبيه الاستعداد قبل الصلاة بربع ساعة
      if (prePrayer) {
        for (final entry in prayers.entries) {
          final before =
              entry.value.subtract(const Duration(minutes: 15));
          if (before.isBefore(now)) continue;
          await scheduleSimple(
              id++,
              '⏳ اقتربت صلاة ${entry.key}',
              'بعد ربع ساعة تقريباً — استعد وتوضأ',
              before);
        }
      }

      // تذكير صيام السنن — مساء اليوم السابق (لتبييت النية)
      if (fastingReminders) {
        final tomorrow = date.add(const Duration(days: 1));
        final title = _fastingTitle(tomorrow);
        final remindAt = times.maghrib.add(const Duration(minutes: 45));
        if (title != null && remindAt.isAfter(now)) {
          await scheduleSimple(
              id++, title, 'بيّت النية من الليل — تقبل الله', remindAt);
        }
      }

      // تذكير ورد الختمة — مساءً
      if (khatmahActive) {
        final wirdTime =
            DateTime(date.year, date.month, date.day, 20, 30);
        if (wirdTime.isAfter(now)) {
          await scheduleSimple(id++, '📖 ورد الختمة',
              'هل أتممت ورد اليوم؟ صفحات قليلة تقربك من الختمة', wirdTime);
        }
      }

      for (final entry in prayers.entries) {
        if (entry.value.isBefore(now)) continue;
        final scheduled = tz.TZDateTime.from(entry.value, tz.local);
        // ثلاث محاولات متدرجة: (دقيق+أذان) → (تقريبي+أذان) → (تقريبي+قصير)
        // حتى لا يسقط إشعار الأذان بصمت أبداً، مع تسجيل أي فشل.
        final attempts = <(AndroidScheduleMode, NotificationDetails)>[
          (AndroidScheduleMode.exactAllowWhileIdle, details),
          (AndroidScheduleMode.inexactAllowWhileIdle, details),
          (AndroidScheduleMode.inexactAllowWhileIdle, _simpleDetails),
        ];
        for (final (mode, d) in attempts) {
          try {
            await _plugin.zonedSchedule(
              id: id++,
              title: '🕌 حان وقت صلاة ${entry.key}',
              body: _bodies[entry.key] ?? 'حيّ على الصلاة',
              scheduledDate: scheduled,
              notificationDetails: d,
              androidScheduleMode: mode,
              payload: adhanPayload,
            );
            break;
          } catch (e, st) {
            await CrashLog.record(
                'adhan schedule ${entry.key} mode=$mode: $e', st);
          }
        }
      }
    }
  }
}

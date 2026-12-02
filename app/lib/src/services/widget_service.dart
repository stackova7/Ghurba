import 'package:flutter/foundation.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../data/surahs.dart';
import 'prayer.dart';

/// تحديث ويدجت الشاشة الرئيسية ببيانات الصلاة القادمة.
Future<void> updateHomeWidget(PrayerInfo info) =>
    updateHomeWidgetRaw(info.nextPrayerName, info.nextTime);

/// نسخة خام تعمل من مهام الخلفية أيضاً.
Future<void> updateHomeWidgetRaw(String prayerName, DateTime time) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    HijriCalendar.setLocal('ar');
    final h = HijriCalendar.now();
    await HomeWidget.saveWidgetData<String>('prayerName', prayerName);
    await HomeWidget.saveWidgetData<String>(
        'prayerTime', DateFormat('HH:mm').format(time));
    await HomeWidget.saveWidgetData<String>('hijri',
        '${arabicDigits(h.hDay)} ${h.getLongMonthName()} ${arabicDigits(h.hYear)}هـ');
    await HomeWidget.updateWidget(
      name: 'GhurbaWidgetProvider',
      androidName: 'GhurbaWidgetProvider',
    );
  } catch (_) {
    // الويدجت غير مثبت أو غير مدعوم — نتجاهل بهدوء.
  }
}

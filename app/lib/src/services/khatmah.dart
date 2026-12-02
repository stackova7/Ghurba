import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/surahs.dart';
import '../prefs.dart';

/// خطة الختمة — ورد يومي بالصفحات حتى إتمام المصحف.
class KhatmahInfo {
  final int days;
  final int dayIndex; // اليوم الحالي من الخطة (يبدأ من 1)
  final int perDay; // صفحات الورد اليومي
  final int wirdStart; // أول صفحة في ورد اليوم
  final int wirdEnd; // آخر صفحة في ورد اليوم
  final int currentPage; // موضع القراءة الحالي
  final double todayProgress; // إنجاز ورد اليوم 0..1
  final double totalProgress; // إنجاز الختمة كاملة 0..1
  final bool finished;

  const KhatmahInfo({
    required this.days,
    required this.dayIndex,
    required this.perDay,
    required this.wirdStart,
    required this.wirdEnd,
    required this.currentPage,
    required this.todayProgress,
    required this.totalProgress,
    required this.finished,
  });
}

/// null = لا توجد خطة نشطة.
final khatmahProvider = Provider<KhatmahInfo?>((ref) {
  final prefs = ref.read(appPrefsProvider);
  // نراقب موضع المصحف لتحديث الورد لحظياً.
  final currentPage = ref.watch(mushafPageProvider);
  // ونراقب إشارة تغيير الخطة.
  ref.watch(khatmahVersionProvider);

  final days = prefs.khatmahDays;
  final start = prefs.khatmahStart;
  if (days == null || start == null) return null;

  final startPage = prefs.khatmahStartPage;
  final totalPages = kMushafPages - startPage + 1;
  final perDay = (totalPages / days).ceil();

  // عند بلوغ آخر صفحة نحسب الختمة مرة واحدة.
  if (currentPage >= kMushafPages && !prefs.khatmahCounted) {
    prefs.markKhatmahCounted();
    prefs.incrementKhatmahs();
  }

  final today = DateTime.now();
  final elapsed = DateTime(today.year, today.month, today.day)
      .difference(DateTime(start.year, start.month, start.day))
      .inDays;
  final dayIndex = (elapsed + 1).clamp(1, days);

  final wirdStart = (startPage + elapsed * perDay).clamp(1, kMushafPages);
  final wirdEnd = (wirdStart + perDay - 1).clamp(1, kMushafPages);

  final readToday = currentPage - wirdStart + 1;
  final todayProgress = (readToday / perDay).clamp(0.0, 1.0);
  final totalProgress =
      ((currentPage - startPage + 1) / totalPages).clamp(0.0, 1.0);

  return KhatmahInfo(
    days: days,
    dayIndex: dayIndex,
    perDay: perDay,
    wirdStart: wirdStart,
    wirdEnd: wirdEnd,
    currentPage: currentPage,
    todayProgress: todayProgress,
    totalProgress: totalProgress,
    finished: currentPage >= kMushafPages,
  );
});

/// إشارة بسيطة تتغير عند بدء/إلغاء الخطة لإعادة الحساب.
class KhatmahVersion extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final khatmahVersionProvider =
    NotifierProvider<KhatmahVersion, int>(KhatmahVersion.new);

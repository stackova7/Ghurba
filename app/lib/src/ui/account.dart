import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/muezzins.dart';
import '../data/surahs.dart';
import '../l10n.dart';
import '../prefs.dart';
import '../services/crash_log.dart';
import '../services/location_service.dart';
import '../services/notifications.dart';
import '../services/prayer.dart';
import '../theme.dart';
import 'downloads_screen.dart';
import 'fonts_screen.dart';
import 'malath.dart';
import 'stats_screen.dart';
import 'themes_screen.dart';
import 'widgets.dart';

/// شاشة الحساب — مطابقة للتصميم: البطاقة الشخصية، الإحصائيات،
/// قائمة الإعدادات بسبعة صفوف، ثم تسجيل الخروج.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  void _editProfile(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final profile = ref.read(profileProvider);
    final nameCtrl = TextEditingController(text: profile.name);
    final tagCtrl = TextEditingController(text: profile.tagline);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text('تعديل الملف الشخصي', style: TextStyle(color: c.text)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: TextStyle(color: c.text),
              decoration: const InputDecoration(labelText: 'الاسم'),
            ),
            TextField(
              controller: tagCtrl,
              style: TextStyle(color: c.text),
              decoration: const InputDecoration(labelText: 'وصف قصير'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: TextStyle(color: c.textDim)),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(profileProvider.notifier)
                  .update(name: nameCtrl.text, tagline: tagCtrl.text);
              Navigator.pop(ctx);
            },
            child: Text('حفظ', style: TextStyle(color: c.gold)),
          ),
        ],
      ),
    );
  }

  /// ورقة إعدادات الإشعارات العامة.
  void _notificationsSheet(BuildContext context) {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Text('الإشعارات',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: c.text)),
              SwitchListTile(
                secondary:
                    Icon(Icons.notifications_outlined, color: c.gold),
                title: Text('الإشعارات العامة',
                    style: TextStyle(fontSize: 15, color: c.text)),
                subtitle: Text('التذكيرات والمحتوى الجديد',
                    style: TextStyle(fontSize: 11, color: c.textDim)),
                value: sheetRef.watch(notificationsProvider),
                onChanged: (v) =>
                    sheetRef.read(notificationsProvider.notifier).set(v),
              ),
              SwitchListTile(
                secondary: Icon(Icons.wb_twilight, color: c.gold),
                title: Text('تذكير أذكار الصباح والمساء',
                    style: TextStyle(fontSize: 15, color: c.text)),
                subtitle: Text('بعد الفجر وبعد العصر حسب مواقيتك',
                    style: TextStyle(fontSize: 11, color: c.textDim)),
                value: sheetRef.watch(adhkarRemindersProvider),
                onChanged: (v) {
                  sheetRef.read(adhkarRemindersProvider.notifier).set(v);
                  // إعادة الجدولة بالإعداد الجديد.
                  sheetRef.invalidate(prayerInfoProvider);
                },
              ),
              SwitchListTile(
                secondary: Icon(Icons.brightness_2_outlined, color: c.gold),
                title: Text('تذكير صيام السنن',
                    style: TextStyle(fontSize: 15, color: c.text)),
                subtitle: Text(
                    'الاثنين والخميس والأيام البيض وعاشوراء وعرفة',
                    style: TextStyle(fontSize: 11, color: c.textDim)),
                value: sheetRef.watch(fastingRemindersProvider),
                onChanged: (v) {
                  sheetRef.read(fastingRemindersProvider.notifier).set(v);
                  sheetRef.invalidate(prayerInfoProvider);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  /// ورقة تنبيهات الصلاة الموحدة: التنبيه، الصوت، طريقة الحساب، المذهب.
  void _prayerSheet(BuildContext context) {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final settings = sheetRef.watch(prayerSettingsProvider);
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text('تنبيهات الصلاة',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: c.text)),
                  ),
                  const SizedBox(height: 8),
                  // زر تجربة الأذان — للتأكد أن الصوت يعمل على الجهاز
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text('جرّب الأذان الآن',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: c.text)),
                              Text(
                                  'إن لم تسمعه: فعّل «غير مقيّد» للبطارية وأذونات المنبهات',
                                  style: TextStyle(
                                      fontSize: 10.5,
                                      color: c.textDim)),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'إيقاف',
                              onPressed: () =>
                                  AdhanNotifications.stopAdhan(),
                              icon: Icon(Icons.stop_circle_outlined,
                                  color: c.textDim),
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: c.gold,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                AdhanNotifications.testAdhan(
                                    muezzinByKey(
                                        sheetRef.read(muezzinProvider)),
                                    fullSound: sheetRef
                                        .read(adhanSoundProvider));
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(const SnackBar(
                                        content: Text(
                                            'يُشغّل الأذان الآن — اضغط ⏹ للإيقاف')));
                              },
                              icon: const Icon(Icons.volume_up,
                                  size: 18, color: Color(0xFF0A1410)),
                              label: const Text('تجربة',
                                  style: TextStyle(
                                      color: Color(0xFF0A1410),
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // اختيار المدينة يدوياً
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.location_city, color: c.gold),
                    title: Text('المدينة',
                        style: TextStyle(fontSize: 15, color: c.text)),
                    subtitle: Text(
                        sheetRef.read(appPrefsProvider).cityName.isEmpty
                            ? (sheetRef
                                    .read(appPrefsProvider)
                                    .detectedCity
                                    .isEmpty
                                ? 'تلقائي حسب موقعك'
                                : 'تلقائي: ${sheetRef.read(appPrefsProvider).detectedCity}')
                            : sheetRef.read(appPrefsProvider).cityName,
                        style:
                            TextStyle(fontSize: 12, color: c.green)),
                    trailing: Icon(Icons.chevron_left, color: c.textDim),
                    onTap: () => _cityPicker(context, sheetRef),
                  ),
                  const Divider(),
                  SwitchListTile(
                    secondary: Icon(Icons.mosque_outlined, color: c.gold),
                    title: Text('تنبيهات الأذان',
                        style: TextStyle(fontSize: 15, color: c.text)),
                    subtitle: Text('إشعار عند دخول وقت كل صلاة',
                        style: TextStyle(fontSize: 11, color: c.textDim)),
                    value: sheetRef.watch(prayerAlertsProvider),
                    onChanged: (v) async {
                      sheetRef.read(prayerAlertsProvider.notifier).set(v);
                      if (v) {
                        await AdhanNotifications.requestPermission();
                        sheetRef.invalidate(prayerInfoProvider);
                      } else {
                        await AdhanNotifications.cancelAll();
                      }
                    },
                  ),
                  SwitchListTile(
                    secondary:
                        Icon(Icons.volume_up_outlined, color: c.gold),
                    title: Text('صوت الأذان الكامل',
                        style: TextStyle(fontSize: 15, color: c.text)),
                    subtitle: Text('أذان بصوت المؤذن مع الإشعار',
                        style: TextStyle(fontSize: 11, color: c.textDim)),
                    value: sheetRef.watch(adhanSoundProvider),
                    onChanged: (v) {
                      sheetRef.read(adhanSoundProvider.notifier).set(v);
                      if (sheetRef.read(prayerAlertsProvider)) {
                        sheetRef.invalidate(prayerInfoProvider);
                      }
                    },
                  ),
                  // اختيار المؤذن
                  ListTile(
                    leading: Icon(Icons.record_voice_over_outlined,
                        color: c.gold),
                    title: Text('المؤذن',
                        style: TextStyle(fontSize: 15, color: c.text)),
                    subtitle: Text(
                        muezzinByKey(sheetRef.watch(muezzinProvider)).name,
                        style: TextStyle(fontSize: 12, color: c.green)),
                    trailing: Icon(Icons.chevron_left, color: c.textDim),
                    onTap: () => _muezzinPicker(context, sheetRef),
                  ),
                  SwitchListTile(
                    secondary: Icon(Icons.timer_outlined, color: c.gold),
                    title: Text('تنبيه قبل الصلاة بربع ساعة',
                        style: TextStyle(fontSize: 15, color: c.text)),
                    subtitle: Text('استعد وتوضأ قبل الأذان',
                        style: TextStyle(fontSize: 11, color: c.textDim)),
                    value: sheetRef.watch(prePrayerProvider),
                    onChanged: (v) {
                      sheetRef.read(prePrayerProvider.notifier).set(v);
                      if (sheetRef.read(prayerAlertsProvider)) {
                        sheetRef.invalidate(prayerInfoProvider);
                      }
                    },
                  ),
                  const Divider(),
                  Text('طريقة الحساب (طرق أهل السنة المعتمدة)',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: c.text)),
                  for (final entry in kSunniMethods.entries)
                    RadioListTile<String>(
                      dense: true,
                      value: entry.key,
                      groupValue: settings.method,
                      activeColor: c.gold,
                      title: Text(entry.value,
                          style: TextStyle(fontSize: 13, color: c.text)),
                      onChanged: (v) {
                        if (v != null) {
                          sheetRef
                              .read(prayerSettingsProvider.notifier)
                              .setMethod(v);
                        }
                      },
                    ),
                  const Divider(),
                  Text('مذهب حساب العصر',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: c.text)),
                  RadioListTile<String>(
                    dense: true,
                    value: 'shafi',
                    groupValue: settings.madhab,
                    activeColor: c.gold,
                    title: Text('الجمهور (الشافعي والمالكي والحنبلي)',
                        style: TextStyle(fontSize: 13, color: c.text)),
                    onChanged: (v) => sheetRef
                        .read(prayerSettingsProvider.notifier)
                        .setMadhab('shafi'),
                  ),
                  RadioListTile<String>(
                    dense: true,
                    value: 'hanafi',
                    groupValue: settings.madhab,
                    activeColor: c.gold,
                    title: Text('الحنفي',
                        style: TextStyle(fontSize: 13, color: c.text)),
                    onChanged: (v) => sheetRef
                        .read(prayerSettingsProvider.notifier)
                        .setMadhab('hanafi'),
                  ),
                  const Divider(),
                  // ===== الضبط اليدوي لكل صلاة (± دقائق) =====
                  Row(
                    children: [
                      Text('تعديل يدوي لكل صلاة',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: c.text)),
                      const Spacer(),
                      if (settings.adjustments.values.any((v) => v != 0))
                        TextButton(
                          onPressed: () {
                            for (final p in kAdjustablePrayers) {
                              sheetRef
                                  .read(prayerSettingsProvider.notifier)
                                  .setAdjustment(p.$1, 0);
                            }
                          },
                          child: Text('تصفير',
                              style: TextStyle(fontSize: 12, color: c.gold)),
                        ),
                    ],
                  ),
                  Text('طابِق مواقيت مسجدك بضبط ± دقائق لكل صلاة',
                      style: TextStyle(fontSize: 11, color: c.textDim)),
                  const SizedBox(height: 6),
                  for (final p in kAdjustablePrayers)
                    _AdjustRow(
                      name: p.$2,
                      minutes: settings.adjustments[p.$1] ?? 0,
                      onStep: (delta) => sheetRef
                          .read(prayerSettingsProvider.notifier)
                          .adjustBy(p.$1, delta),
                    ),
                  const Divider(),
                  // ===== قاعدة خطوط العرض العالية =====
                  Text('المناطق ذات خطوط العرض العالية',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: c.text)),
                  Text(
                      'لحساب الفجر والعشاء حيث لا يغيب الشفق صيفاً. «تلقائي» يناسب معظم البلدان.',
                      style: TextStyle(fontSize: 11, color: c.textDim)),
                  for (final entry in kHighLatRules.entries)
                    RadioListTile<String>(
                      dense: true,
                      value: entry.key,
                      groupValue: settings.highLatRule,
                      activeColor: c.gold,
                      title: Text(entry.value,
                          style: TextStyle(fontSize: 13, color: c.text)),
                      onChanged: (v) {
                        if (v != null) {
                          sheetRef
                              .read(prayerSettingsProvider.notifier)
                              .setHighLatRule(v);
                        }
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// النسخ الاحتياطي: تصدير كملف/حافظة أو استيراد من الحافظة.
  void _backupSheet(BuildContext context, WidgetRef ref, AppPrefs prefs) {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            Text('النسخ الاحتياطي',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: c.text)),
            Text('مفضلتك، خطتك، إعداداتك، ومواضع قراءتك',
                style: TextStyle(fontSize: 12, color: c.textDim)),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.upload_outlined, color: c.gold),
              title: Text('تصدير نسخة (مشاركة ملف)',
                  style: TextStyle(color: c.text)),
              subtitle: Text('احفظه في Google Drive أو أرسله لنفسك',
                  style: TextStyle(fontSize: 11, color: c.textDim)),
              onTap: () async {
                try {
                  final json = const JsonEncoder.withIndent('  ')
                      .convert(prefs.exportData());
                  final dir = await getTemporaryDirectory();
                  final now = DateTime.now();
                  final file = File(
                      '${dir.path}/ghurba_backup_${now.year}-${now.month}-${now.day}.json');
                  await file.writeAsString(json);
                  await SharePlus.instance.share(ShareParams(
                    files: [XFile(file.path)],
                    text: 'نسخة غرباء الاحتياطية',
                  ));
                } catch (_) {}
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: Icon(Icons.copy_all_outlined, color: c.gold),
              title: Text('نسخ للحافظة', style: TextStyle(color: c.text)),
              onTap: () {
                Clipboard.setData(ClipboardData(
                    text: jsonEncode(prefs.exportData())));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('نُسخت النسخة الاحتياطية للحافظة')));
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.download_outlined, color: c.green),
              title: Text('استيراد من الحافظة',
                  style: TextStyle(color: c.text)),
              subtitle: Text(
                  'انسخ محتوى ملف النسخة الاحتياطية ثم اضغط هنا',
                  style: TextStyle(fontSize: 11, color: c.textDim)),
              onTap: () async {
                final clip = await Clipboard.getData('text/plain');
                var imported = 0;
                try {
                  final parsed = jsonDecode(clip?.text ?? '');
                  if (parsed is Map<String, dynamic>) {
                    imported = await prefs.importData(parsed);
                  }
                } catch (_) {}
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (imported > 0) {
                  // إعادة تحميل كل الحالة بالبيانات المستوردة.
                  ref.invalidate(profileProvider);
                  ref.invalidate(lastReadProvider);
                  ref.invalidate(favoritesProvider);
                  ref.invalidate(prayerSettingsProvider);
                  ref.invalidate(darkModeProvider);
                  ref.invalidate(favoriteReciterProvider);
                  ref.invalidate(quranFontProvider);
                  ref.invalidate(uiFontProvider);
                  ref.invalidate(mushafPageProvider);
                  ref.invalidate(prayerInfoProvider);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                          'استُعيدت النسخة (${arabicDigits(imported)} عنصراً) ✓')));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'الحافظة لا تحتوي نسخة غرباء صالحة')));
                }
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  /// عارض سجل التشخيص (الأعطال).
  void _diagnostics(BuildContext context) async {
    final c = context.gc;
    final log = await CrashLog.read();
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('سجل التشخيص',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: c.text)),
              const SizedBox(height: 10),
              Flexible(
                child: log.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text('لا أخطاء مسجلة — الحمد لله ✓',
                            style: TextStyle(color: c.green)),
                      )
                    : SingleChildScrollView(
                        child: Text(log,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                                fontSize: 10,
                                height: 1.4,
                                color: c.textDim)),
                      ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: log));
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('نُسخ السجل')));
                    },
                    child: Text('نسخ', style: TextStyle(color: c.gold)),
                  ),
                  TextButton(
                    onPressed: () async {
                      await CrashLog.clear();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child:
                        Text('مسح', style: TextStyle(color: c.danger)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// اختيار المؤذن مع معاينة صوته.
  void _muezzinPicker(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, mRef, _) {
          final selected = mRef.watch(muezzinProvider);
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 14),
                Text('اختر المؤذن',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: c.text)),
                Text('اضغط ▶ لسماع معاينة',
                    style: TextStyle(fontSize: 12, color: c.textDim)),
                const SizedBox(height: 6),
                for (final m in kMuezzins)
                  RadioListTile<String>(
                    value: m.key,
                    groupValue: selected,
                    activeColor: c.gold,
                    title: Text(m.name,
                        style: TextStyle(fontSize: 15, color: c.text)),
                    subtitle: Text(m.origin,
                        style:
                            TextStyle(fontSize: 12, color: c.textDim)),
                    secondary: IconButton(
                      icon: Icon(Icons.play_circle_outline,
                          color: c.green),
                      onPressed: () =>
                          AdhanNotifications.previewAdhan(m),
                    ),
                    onChanged: (v) {
                      if (v == null) return;
                      mRef.read(muezzinProvider.notifier).set(v);
                      // إعادة الجدولة بالمؤذن الجديد.
                      if (mRef.read(prayerAlertsProvider)) {
                        mRef.invalidate(prayerInfoProvider);
                      }
                    },
                  ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextButton.icon(
                    onPressed: () => AdhanNotifications.stopAdhan(),
                    icon: Icon(Icons.stop_circle_outlined,
                        color: c.textDim),
                    label: Text('إيقاف المعاينة',
                        style: TextStyle(color: c.textDim)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// اختيار المدينة يدوياً — يضبط الإحداثيات وطريقة الحساب المناسبة.
  void _cityPicker(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final prefs = ref.read(appPrefsProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            Text('اختر مدينتك',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: c.text)),
            const SizedBox(height: 4),
            ListTile(
              leading: Icon(Icons.my_location, color: c.green),
              title: Text('استخدم موقعي الحالي (GPS)',
                  style: TextStyle(color: c.text)),
              subtitle: Text('يكتشف مدينتك تلقائياً',
                  style: TextStyle(fontSize: 11, color: c.textDim)),
              onTap: () async {
                Navigator.pop(ctx);
                // مؤشر أثناء التحديد
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('جارٍ تحديد موقعك…')));
                }
                final result = await useCurrentLocation(prefs);
                ref.invalidate(prayerInfoProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(result.success
                        ? (result.cityName.isEmpty
                            ? 'تم تحديد موقعك ✓'
                            : 'موقعك: ${result.cityName} ✓')
                        : result.error),
                  ));
                }
              },
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final city in kCityPresets)
                    ListTile(
                      leading:
                          Icon(Icons.location_on_outlined, color: c.gold),
                      title: Text(city.name,
                          style: TextStyle(color: c.text)),
                      onTap: () async {
                        await prefs.setCityName(city.name);
                        await prefs.setCoords(city.lat, city.lng);
                        await prefs.setCalcMethod(city.method);
                        ref
                            .read(prayerSettingsProvider.notifier)
                            .setMethod(city.method);
                        ref.invalidate(prayerInfoProvider);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// مختار ثيمات الألوان مع معاينة كل ثيم.
  /// قائمة اختيار اللغة.
  void _languagePicker(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, lRef, _) {
          final current = lRef.watch(languageProvider);
          return SafeArea(
            child: Container(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.75),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 14),
                  Text(tr('اللغة', 'Language'),
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: c.text)),
                  Text('${arabicDigits(kLanguages.length)} لغة',
                      style: TextStyle(fontSize: 12, color: c.textDim)),
                  const SizedBox(height: 8),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final (code, native, english) in kLanguages)
                          ListTile(
                            leading: Icon(
                              current == code
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: current == code ? c.gold : c.textDim,
                            ),
                            title: Text(native,
                                style: TextStyle(
                                    fontSize: 16, color: c.text)),
                            subtitle: Text(english,
                                style: TextStyle(
                                    fontSize: 11, color: c.textDim)),
                            onTap: () {
                              lRef
                                  .read(languageProvider.notifier)
                                  .set(code);
                              Navigator.pop(ctx);
                            },
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                        'نصوص القرآن والأذكار تبقى بالعربية دائماً',
                        style: TextStyle(fontSize: 11, color: c.textDim)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _logout(BuildContext context, WidgetRef ref, AppPrefs prefs) {
    final c = context.gc;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text('تسجيل الخروج', style: TextStyle(color: c.text)),
        content: Text(
            'لا يوجد حساب سحابي في هذه النسخة — بياناتك كلها على جهازك.\nهل تريد إعادة تعيين بيانات التطبيق؟',
            style: TextStyle(color: c.textDim, height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: TextStyle(color: c.textDim)),
          ),
          TextButton(
            onPressed: () async {
              await prefs.resetAll();
              if (ctx.mounted) Navigator.pop(ctx);
              ref.invalidate(profileProvider);
              ref.invalidate(lastReadProvider);
              ref.invalidate(favoritesProvider);
              ref.invalidate(prayerSettingsProvider);
              ref.invalidate(prayerAlertsProvider);
              ref.invalidate(adhanSoundProvider);
              ref.invalidate(notificationsProvider);
              ref.invalidate(darkModeProvider);
            },
            child:
                Text('مسح البيانات', style: TextStyle(color: c.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final profile = ref.watch(profileProvider);
    final dark = ref.watch(darkModeProvider);
    final lastRead = ref.watch(lastReadProvider);
    final prefs = ref.read(appPrefsProvider);
    final progress = readingProgress(lastRead.surah, lastRead.ayah);

    return Scaffold(
      appBar: ghurbaAppBar(context, onSettings: () {}),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // البطاقة الشخصية — الاسم يساراً والزخرفة يميناً
          GhurbaCard(
            padding: const EdgeInsets.all(20),
            child: ltr(Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.name,
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: c.gold)),
                      Text(profile.tagline,
                          style:
                              TextStyle(fontSize: 15, color: c.textDim)),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: () => _editProfile(context, ref),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: c.cardBorder),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: Icon(Icons.edit_outlined,
                            size: 15, color: c.text),
                        label: Text('تعديل الملف الشخصي',
                            style:
                                TextStyle(fontSize: 12, color: c.text)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.gold, width: 1),
                  ),
                  child: ClipOval(
                    child: Image.asset('assets/art/header_mosque.png',
                        width: 120, height: 120, fit: BoxFit.cover),
                  ),
                ),
              ],
            )),
          ),
          const SizedBox(height: 16),

          // الإحصائيات — بترتيب التصميم، لمسها تفتح الإحصائيات الكاملة
          GhurbaCard(
            padding: const EdgeInsets.symmetric(vertical: 18),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const StatsScreen())),
            child: ltr(Row(
              children: [
                _Stat(
                  icon: Icons.headphones_outlined,
                  value: arabicDigits(prefs.listenSessions),
                  label: tr('سلاسل مستمعة', 'Listening'),
                ),
                _divider(c),
                _Stat(
                  icon: Icons.calendar_month_outlined,
                  value: arabicDigits(prefs.streak),
                  label: tr('أيام متتابعة', 'Day streak'),
                ),
                _divider(c),
                _Stat(
                  icon: Icons.menu_book_outlined,
                  value: '${arabicDigits((progress * 100).round())}٪',
                  label: tr('تقدم القراءة', 'Reading'),
                ),
              ],
            )),
          ),
          const SizedBox(height: 16),

          // الإعدادات — سبعة صفوف بترتيب التصميم تماماً
          GhurbaCard(
            padding: EdgeInsets.zero,
            child: ltr(Column(
              children: [
                _SettingTile(
                  icon: Icons.notifications_outlined,
                  title: tr('الإشعارات', 'Notifications'),
                  onTap: () => _notificationsSheet(context),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.mosque_outlined,
                  title: tr('تنبيهات الصلاة', 'Prayer Alerts'),
                  onTap: () => _prayerSheet(context),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary:
                      Icon(Icons.nightlight_outlined, color: c.gold),
                  title: Text(tr('الوضع الداكن', 'Dark Mode'),
                      style: TextStyle(fontSize: 15, color: c.text)),
                  value: dark,
                  onChanged: (v) =>
                      ref.read(darkModeProvider.notifier).set(v),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.palette_outlined,
                  title: tr('ثيم الألوان', 'Color Theme'),
                  trailingText: kThemes
                      .firstWhere((t) => t.id == ref.watch(themeIdProvider),
                          orElse: () => kThemes.first)
                      .name,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ThemesScreen()),
                  ),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.text_format,
                  title: tr('الخطوط', 'Fonts'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FontsScreen()),
                  ),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.language_outlined,
                  title: tr('اللغة', 'Language'),
                  trailingText: kLanguages
                      .firstWhere(
                          (l) => l.$1 == ref.watch(languageProvider),
                          orElse: () => kLanguages.first)
                      .$2,
                  onTap: () => _languagePicker(context, ref),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.download_outlined,
                  title: tr('التحميلات دون اتصال', 'Offline Downloads'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const DownloadsScreen()),
                  ),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.favorite_outline,
                  title: tr('المفضلة', 'Favorites'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const FavoritesScreen()),
                  ),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.backup_outlined,
                  title: tr('النسخ الاحتياطي', 'Backup'),
                  onTap: () => _backupSheet(context, ref, prefs),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.bug_report_outlined,
                  title: tr('سجل التشخيص', 'Diagnostics'),
                  onTap: () => _diagnostics(context),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.shield_outlined,
                  title: tr('الخصوصية', 'Privacy'),
                  onTap: () => showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: c.surface,
                      title:
                          Text('الخصوصية', style: TextStyle(color: c.text)),
                      content: Text(
                        'كل بياناتك (الأسماء، المفضلة، مواضع القراءة) تُحفظ على جهازك فقط ولا تُرسل لأي خادم. يُستخدم موقعك محلياً لحساب مواقيت الصلاة فقط.',
                        style: TextStyle(color: c.textDim, height: 1.7),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child:
                              Text('حسناً', style: TextStyle(color: c.gold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )),
          ),
          const SizedBox(height: 16),

          // تسجيل الخروج — كما في التصميم
          GhurbaCard(
            onTap: () => _logout(context, ref, prefs),
            child: Center(
              child: ltr(Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.logout, color: c.danger, size: 20),
                  const SizedBox(width: 10),
                  Text(tr('تسجيل الخروج', 'Sign out'),
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: c.danger)),
                ],
              )),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _divider(GhurbaColors c) =>
      Container(width: 1, height: 64, color: c.cardBorder);
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return ListTile(
      leading: Icon(icon, color: c.gold),
      title: Text(title, style: TextStyle(fontSize: 15, color: c.text)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(trailingText!,
                style: TextStyle(fontSize: 13, color: c.textDim)),
          const SizedBox(width: 4),
          Icon(Icons.chevron_left, size: 20, color: c.textDim),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _Stat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.surface,
              border: Border.all(color: c.cardBorder),
            ),
            child: Icon(icon, color: c.gold, size: 24),
          ),
          const SizedBox(height: 10),
          Text(value,
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: c.gold)),
          Text(label, style: TextStyle(fontSize: 11, color: c.textDim)),
        ],
      ),
    );
  }
}

/// صف ضبط وقت صلاة واحدة (± دقائق) بأزرار ناقص/زائد.
class _AdjustRow extends StatelessWidget {
  final String name;
  final int minutes;
  final ValueChanged<int> onStep;

  const _AdjustRow({
    required this.name,
    required this.minutes,
    required this.onStep,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final label = minutes == 0
        ? 'بلا تعديل'
        : '${minutes > 0 ? '+' : '−'}${arabicDigits(minutes.abs())} د';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(name, style: TextStyle(fontSize: 14, color: c.text)),
          const Spacer(),
          _stepBtn(context, Icons.remove,
              minutes > -59 ? () => onStep(-1) : null),
          SizedBox(
            width: 82,
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: minutes == 0 ? c.textDim : c.gold)),
          ),
          _stepBtn(context, Icons.add,
              minutes < 59 ? () => onStep(1) : null),
        ],
      ),
    );
  }

  Widget _stepBtn(BuildContext context, IconData icon, VoidCallback? onTap) {
    final c = context.gc;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.cardBorder),
        ),
        child:
            Icon(icon, size: 18, color: onTap == null ? c.textDim : c.gold),
      ),
    );
  }
}

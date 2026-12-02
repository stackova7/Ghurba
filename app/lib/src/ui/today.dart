import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import '../data/surahs.dart';
import '../l10n.dart';
import '../prefs.dart';
import '../services/khatmah.dart';
import '../services/prayer.dart';
import '../theme.dart';
import 'khutab.dart';
import 'qibla.dart';
import 'quran.dart';
import 'shell.dart';
import 'widgets.dart';

/// شاشة اليوم — مطابقة للتصميم: التحية يساراً والزخرفة يميناً،
/// بطاقة الصلاة، حلقة التقدم، ثم شبكة الاستكشاف صفاً واحداً.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // تحديث العدّاد التنازلي للصلاة القادمة كل 30 ثانية.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _countdown(DateTime target) {
    final diff = target.difference(DateTime.now());
    if (diff.isNegative) return 'الآن';
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return '${arabicDigits(h)}:${arabicDigits(m.toString().padLeft(2, '0'))}';
  }

  String _hijriToday() {
    HijriCalendar.setLocal('ar');
    final h = HijriCalendar.now();
    return '${arabicDigits(h.hDay)} ${h.getLongMonthName()} ${arabicDigits(h.hYear)}هـ';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final profile = ref.watch(profileProvider);
    final prayer = ref.watch(prayerInfoProvider);
    final lastRead = ref.watch(lastReadProvider);
    final plan = ref.watch(khatmahProvider);
    // مع خطة نشطة تعرض الحلقة إنجاز ورد اليوم، وإلا التقدم العام.
    final progress = plan?.todayProgress ??
        readingProgress(lastRead.surah, lastRead.ayah);
    final progressTitle = plan == null
        ? tr('تقدمك اليومي في القرآن', 'Your daily Quran progress')
        : tr('ورد اليوم من الختمة', "Today's khatmah portion");
    final progressSubtitle = plan == null
        ? tr('استمر، أنت على الطريق الصحيح', 'Keep going — you are on track')
        : plan.finished
            ? tr('أتممت الختمة! تقبل الله منك 🎉',
                'Khatmah complete! May Allah accept 🎉')
            : '${tr('ص', 'pp.')} ${arabicDigits(plan.wirdStart)}–${arabicDigits(plan.wirdEnd)} · ${tr('اليوم', 'Day')} ${arabicDigits(plan.dayIndex)}/${arabicDigits(plan.days)}';
    final surahName =
        kSurahs.firstWhere((s) => s.number == lastRead.surah).name;

    return Scaffold(
      appBar: ghurbaAppBar(context,
          onSettings: () => ref.read(tabIndexProvider.notifier).set(4)),
      body: RefreshIndicator(
        color: c.gold,
        onRefresh: () async => ref.invalidate(prayerInfoProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // التحية يميناً والزخرفة يساراً — اتجاه عربي صحيح
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('السلام عليكم', 'Assalamu alaikum'),
                          style:
                              TextStyle(fontSize: 17, color: c.text)),
                      Text(profile.name,
                          style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: c.gold)),
                      Text(profile.tagline,
                          style:
                              TextStyle(fontSize: 14, color: c.textDim)),
                      const SizedBox(height: 6),
                      Text(_hijriToday(),
                          style: TextStyle(
                              fontSize: 12, color: c.goldLight)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.cardBorder),
                  ),
                  child: ClipOval(
                    child: Image.asset('assets/art/header_mosque.png',
                        width: 130, height: 130, fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // بطاقة الصلاة القادمة
            prayer.when(
              loading: () => GhurbaCard(
                child: SizedBox(
                  height: 150,
                  child: Center(
                      child: CircularProgressIndicator(color: c.gold)),
                ),
              ),
              error: (e, _) => GhurbaCard(
                child: Column(
                  children: [
                    Text('تعذر حساب مواقيت الصلاة',
                        style: TextStyle(color: c.text)),
                    TextButton(
                      onPressed: () => ref.invalidate(prayerInfoProvider),
                      child: Text('إعادة المحاولة',
                          style: TextStyle(color: c.gold)),
                    ),
                  ],
                ),
              ),
              data: (info) => GhurbaCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: 210,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // سماء المسجد في الجهة اليسرى (النص يبدأ من اليمين)
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        child: ShaderMask(
                          shaderCallback: (rect) => LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.white,
                              Colors.white.withValues(alpha: 0),
                            ],
                          ).createShader(rect),
                          blendMode: BlendMode.dstIn,
                          child: Image.asset(
                            'assets/art/bg_card_mosque.png',
                            fit: BoxFit.cover,
                            width: 230,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: (Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                // الشمس داخل دائرة زخرفية — تفتح اتجاه القبلة
                                InkWell(
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const QiblaScreen()),
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(50),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: c.cardBorder, width: 1.5),
                                    ),
                                    child: Icon(Icons.wb_sunny,
                                        color: c.goldLight, size: 30),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        tr('الصلاة القادمة',
                                            'Next Prayer'),
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: c.textDim)),
                                    Text(
                                        L10n.isEnglish
                                            ? prayerLabel(
                                                info.nextPrayer)
                                            : info.nextPrayerName,
                                        style: TextStyle(
                                            fontSize: 27,
                                            fontWeight: FontWeight.bold,
                                            color: c.text)),
                                  ],
                                ),
                              ],
                            ),
                            const Spacer(),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  DateFormat('HH:mm').format(info.nextTime),
                                  style: TextStyle(
                                      fontSize: 46,
                                      fontWeight: FontWeight.bold,
                                      color: c.gold),
                                ),
                                const SizedBox(width: 14),
                                Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 10),
                                  child: Text.rich(
                                    TextSpan(children: [
                                      TextSpan(
                                          text: L10n.isEnglish
                                              ? '${prayerLabel(info.nextPrayer)} in '
                                              : '${info.nextPrayerName} بعد ',
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: c.textDim)),
                                      TextSpan(
                                          text:
                                              _countdown(info.nextTime),
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: c.green)),
                                    ]),
                                  ),
                                ),
                              ],
                            ),
                            if (info.usedFallback)
                              Text(
                                'حسب توقيت مكة — فعّل الموقع لدقة أعلى',
                                style: TextStyle(
                                    fontSize: 10, color: c.textDim),
                              ),
                          ],
                        )),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // تقدمك اليومي في القرآن
            GhurbaCard(
              padding: const EdgeInsets.all(18),
              onTap: () => openReader(context, lastRead.surah,
                  scrollToAyah: lastRead.ayah),
              child: Column(
                children: [
                  Row(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => SizedBox(
                          width: 96,
                          height: 96,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 96,
                                height: 96,
                                child: CircularProgressIndicator(
                                  value: value,
                                  strokeWidth: 8,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: c.surface,
                                  color: c.green,
                                ),
                              ),
                              Text(
                                  '${arabicDigits((value * 100).round())}٪',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: c.text)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(progressTitle,
                                style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    color: c.text)),
                            const SizedBox(height: 4),
                            Text(progressSubtitle,
                                style: TextStyle(
                                    fontSize: 13, color: c.textDim)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // استئناف القراءة
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: c.cardBorder),
                          ),
                          child: Text('📖',
                              style: const TextStyle(fontSize: 16)),
                        ),
                        Expanded(
                          child: Text(
                            'استئناف القراءة — سورة $surahName · الآية ${arabicDigits(lastRead.ayah)}',
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(fontSize: 13, color: c.green),
                          ),
                        ),
                        Icon(Icons.chevron_left,
                            size: 22, color: c.gold),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SectionHeader(title: tr('استكشف', 'Explore')),
            // صف واحد من أربع بطاقات — القرآن أولها من البداية
            Row(
              children: [
                _ExploreTile(
                  art: 'assets/art/tile_quran.png',
                  title: tr('القرآن', 'Quran'),
                  subtitle: tr('تلاوة وتدبر', 'Read & reflect'),
                  onTap: () => ref.read(tabIndexProvider.notifier).set(1),
                ),
                const SizedBox(width: 10),
                _ExploreTile(
                  art: 'assets/art/tile_audio.png',
                  title: tr('الصوتيات', 'Audio'),
                  subtitle: tr('استمع وتدبر', 'Listen'),
                  onTap: () => ref.read(tabIndexProvider.notifier).set(2),
                ),
                const SizedBox(width: 10),
                _ExploreTile(
                  art: 'assets/art/tile_malath.png',
                  title: tr('الملاذ', 'Sanctuary'),
                  subtitle: tr('راحة وطمأنينة', 'Peace & calm'),
                  onTap: () => ref.read(tabIndexProvider.notifier).set(3),
                ),
                const SizedBox(width: 10),
                _ExploreTile(
                  art: 'assets/art/tile_khutab.png',
                  title: tr('الخطب', 'Khutab'),
                  subtitle: tr('كلمات تثير القلب', 'Words that move'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const KhutabScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // مواقيت اليوم كاملة
            prayer.maybeWhen(
              data: (info) => GhurbaCard(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final (name, time) in info.allTimes)
                      Column(
                        children: [
                          Text(name,
                              style: TextStyle(
                                  fontSize: 11, color: c.textDim)),
                          const SizedBox(height: 4),
                          Text(DateFormat('HH:mm').format(time),
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      name == kPrayerNames[info.nextPrayer]
                                          ? c.gold
                                          : c.text)),
                        ],
                      ),
                  ],
                ),
              ),
              orElse: () => const SizedBox.shrink(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ExploreTile extends StatelessWidget {
  final String art;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExploreTile({
    required this.art,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Expanded(
      child: GhurbaCard(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(art,
                  height: 62, width: 70, fit: BoxFit.cover),
            ),
            const SizedBox(height: 8),
            Text(title,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: c.text)),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 9.5, color: c.textDim)),
          ],
        ),
      ),
    );
  }
}

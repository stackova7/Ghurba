import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/surahs.dart';
import '../prefs.dart';
import '../l10n.dart';
import '../theme.dart';
import 'widgets.dart';

/// شاشة الإحصائيات الروحية.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final prefs = ref.read(appPrefsProvider);
    final lastRead = ref.watch(lastReadProvider);
    final favs = ref.watch(favoritesProvider);
    final favRec = ref.watch(favRecitationsProvider);
    final progress = readingProgress(lastRead.surah, lastRead.ayah);

    final items = <(IconData, String, String, Color)>[
      (
        Icons.auto_stories,
        arabicDigits(prefs.khatmahsCompleted),
        'ختمات مكتملة',
        c.gold
      ),
      (
        Icons.local_fire_department,
        arabicDigits(prefs.streak),
        'أيام متتابعة حالياً',
        c.green
      ),
      (
        Icons.emoji_events_outlined,
        arabicDigits(prefs.longestStreak),
        'أطول سلسلة',
        c.gold
      ),
      (
        Icons.fingerprint,
        arabicDigits(prefs.tasbihTotal),
        'مرات التسبيح',
        c.green
      ),
      (
        Icons.menu_book_outlined,
        '${arabicDigits((progress * 100).round())}٪',
        'تقدم القراءة',
        c.gold
      ),
      (
        Icons.headphones_outlined,
        arabicDigits(prefs.listenSessions),
        'جلسات استماع',
        c.green
      ),
      (
        Icons.favorite_outline,
        arabicDigits(favs.length),
        'أذكار مفضلة',
        c.gold
      ),
      (
        Icons.queue_music_outlined,
        arabicDigits(favRec.length),
        'تلاوات مفضلة',
        c.green
      ),
    ];

    return Scaffold(
      appBar: AppBar(
          title: Text(tr('إحصائياتي الروحية', 'My Spiritual Stats'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GhurbaCard(
            padding: const EdgeInsets.all(20),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [c.card, c.surface],
            ),
            child: Column(
              children: [
                Text('🌙', style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 8),
                Text(
                  prefs.khatmahsCompleted > 0
                      ? 'أتممت ${arabicDigits(prefs.khatmahsCompleted)} ختمة — بارك الله فيك'
                      : 'رحلتك مع القرآن بدأت — واصل الخير',
                  textAlign: TextAlign.center,
                  style: quranStyle(context, size: 19, color: c.goldLight),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              for (final (icon, value, label, color) in items)
                GhurbaCard(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: color, size: 28),
                      const SizedBox(height: 8),
                      Text(value,
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: color)),
                      Text(label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12, color: c.textDim)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

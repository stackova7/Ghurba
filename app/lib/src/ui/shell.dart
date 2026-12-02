import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n.dart';
import '../prefs.dart';
import '../services/notifications.dart';
import '../services/prayer.dart';
import 'account.dart';
import 'audio.dart';
import 'malath.dart';
import 'quran.dart';
import 'today.dart';
import 'widgets.dart';

class TabIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void set(int i) => state = i;
}

final tabIndexProvider =
    NotifierProvider<TabIndexNotifier, int>(TabIndexNotifier.new);

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  @override
  void initState() {
    super.initState();
    // تحديث سلسلة الأيام + الأذونات بالتسلسل (حوار واحد في كل مرة).
    Future.microtask(() async {
      ref.read(appPrefsProvider).touchStreak();
      if (!kIsWeb) {
        await AdhanNotifications.requestPermission();
        // بعد إغلاق حوار الإشعارات نعيد حساب المواقيت
        // ليظهر حوار إذن الموقع دون تصادم.
        ref.invalidate(prayerInfoProvider);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(tabIndexProvider);

    const screens = [
      TodayScreen(),
      QuranScreen(),
      AudioScreen(),
      MalathScreen(),
      AccountScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: index, children: screens),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          // ترتيب عربي صحيح: «اليوم» أول تبويب من اليمين.
          BottomNavigationBar(
            currentIndex: index,
            onTap: (i) => ref.read(tabIndexProvider.notifier).set(i),
            items: [
              BottomNavigationBarItem(
                  icon: const Icon(Icons.home_outlined),
                  activeIcon: const Icon(Icons.home),
                  label: tr('اليوم', 'Today')),
              BottomNavigationBarItem(
                  icon: const Icon(Icons.menu_book_outlined),
                  activeIcon: const Icon(Icons.menu_book),
                  label: tr('القرآن', 'Quran')),
              BottomNavigationBarItem(
                  icon: const Icon(Icons.headphones_outlined),
                  activeIcon: const Icon(Icons.headphones),
                  label: tr('الصوتيات', 'Audio')),
              BottomNavigationBarItem(
                  icon: const Icon(Icons.spa_outlined),
                  activeIcon: const Icon(Icons.spa),
                  label: tr('الملاذ', 'Sanctuary')),
              BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline),
                  activeIcon: const Icon(Icons.person),
                  label: tr('الحساب', 'Account')),
            ],
          ),
        ],
      ),
    );
  }
}

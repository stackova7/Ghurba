import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/adhkar.dart';
import '../data/surahs.dart';
import '../prefs.dart';
import '../services/player.dart';
import '../services/remote_content.dart';
import '../l10n.dart';
import '../theme.dart';
import '../data/ahadith.dart';
import 'asma_screen.dart';
import 'books_screen.dart';
import 'hisn_screen.dart';
import 'share_ayah.dart';
import 'shell.dart';
import 'widgets.dart';

/// تشغيل تلاوة ذكر من حصن المسلم — أو تنبيه إن لم يتوفر له صوت.
void playZikr(BuildContext context, WidgetRef ref, Zikr zikr,
    {String? title}) {
  final url = zikr.audioUrl;
  if (url == null) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('هذا الدعاء قرآني وليس له تلاوة في حصن المسلم')));
    return;
  }
  ref.read(playerProvider.notifier).playQueue([
    Track(
      url: url,
      title: title ?? 'دعاء اليوم',
      subtitle: 'حصن المسلم 🤲',
    ),
  ]);
}

class MalathScreen extends ConsumerWidget {
  const MalathScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final favorites = ref.watch(favoritesProvider);
    final dua = duaOfTheDay();
    // أذكار لوحة التحكم تُضاف بعد التصنيفات المضمّنة.
    final remoteCategories =
        ref.watch(remoteAdhkarProvider).value ?? const <ZikrCategory>[];
    final categories = [...kZikrCategories, ...remoteCategories];

    return Scaffold(
      appBar: ghurbaAppBar(context,
          onSettings: () => ref.read(tabIndexProvider.notifier).set(4)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // العنوان يساراً والزخرفة يميناً — كما في التصميم
          ltr(Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('الملاذ', 'Sanctuary'),
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: c.text)),
                    Text(tr('مساحة هادئة', 'A quiet space'),
                        style:
                            TextStyle(fontSize: 15, color: c.textDim)),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(60),
                child: Image.asset('assets/art/malath_ornament.png',
                    width: 104, height: 130, fit: BoxFit.cover),
              ),
            ],
          )),
          const SizedBox(height: 16),

          // دعاء اليوم — كما في التصميم (ارتفاع مرن حسب طول الدعاء)
          GhurbaCard(
            padding: EdgeInsets.zero,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  // صورة خافتة كخلفية فقط حتى لا تُصعّب قراءة الدعاء.
                  child: Opacity(
                    opacity: 0.28,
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
                      child: Image.asset('assets/art/bg_card_mosque.png',
                          fit: BoxFit.cover, width: 200),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: ltr(Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: c.cardBorder),
                            ),
                            child: const Text('🤲',
                                style: TextStyle(fontSize: 24)),
                          ),
                          const SizedBox(width: 12),
                          Text(tr('دعاء اليوم', 'Dua of the Day'),
                              style: TextStyle(
                                  fontSize: 16, color: c.goldLight)),
                          const Spacer(),
                          // مشاركة الدعاء كصورة
                          IconButton(
                            iconSize: 22,
                            tooltip: 'مشاركة كصورة',
                            icon: Icon(Icons.image_outlined, color: c.gold),
                            onPressed: () => showShareCardDialog(context,
                                text: dua.text, caption: dua.source),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // النص كامل — يلتف على كامل عرض البطاقة
                      SizedBox(
                        width: double.infinity,
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(dua.text,
                              style: quranStyle(context,
                                  size: 23, height: 1.8)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(dua.source,
                            style: TextStyle(
                                fontSize: 12, color: c.goldLight)),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: c.gold),
                            ),
                            child: IconButton(
                              icon: Icon(Icons.play_arrow,
                                  color: c.goldLight),
                              onPressed: () =>
                                  playZikr(context, ref, dua),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(tr('استمع للدعاء', 'Listen to the dua'),
                              style: TextStyle(
                                  fontSize: 15, color: c.green)),
                          const Spacer(),
                          IconButton(
                            iconSize: 20,
                            icon: Icon(
                              favorites.contains(dua.id)
                                  ? Icons.favorite
                                  : Icons.favorite_outline,
                              color: c.gold,
                            ),
                            onPressed: () => ref
                                .read(favoritesProvider.notifier)
                                .toggle(dua.id),
                          ),
                          IconButton(
                            iconSize: 20,
                            icon: Icon(Icons.copy_outlined,
                                color: c.textDim),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(
                                  text: '${dua.text}\n${dua.source}'));
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(const SnackBar(
                                      content: Text('تم نسخ الدعاء')));
                            },
                          ),
                        ],
                      ),
                    ],
                  )),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // المفضلة — كما في التصميم
          GhurbaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            ),
            child: ltr(Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.cardBorder),
                  ),
                  child: Icon(Icons.favorite_outline, color: c.gold),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('المفضلة', 'Favorites'),
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: c.goldLight)),
                      Text('${arabicDigits(favorites.length)} أدعية محفوظة',
                          style:
                              TextStyle(fontSize: 13, color: c.textDim)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left, color: c.gold),
              ],
            )),
          ),

          const SizedBox(height: 12),

          // حديث اليوم
          Builder(builder: (context) {
            final hadith = hadithOfTheDay();
            return GhurbaCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.format_quote, size: 20, color: c.gold),
                      const SizedBox(width: 8),
                      Text(tr('حديث اليوم', 'Hadith of the Day'),
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: c.goldLight)),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.image_outlined,
                            size: 20, color: c.gold),
                        tooltip: 'مشاركة كصورة',
                        onPressed: () => showShareCardDialog(context,
                            text: hadith.text,
                            caption: 'قال ﷺ — ${hadith.source}'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('«${hadith.text}»',
                      style: quranStyle(context, size: 21, height: 1.9)),
                  const SizedBox(height: 8),
                  Text('${hadith.source} — قال رسول الله ﷺ',
                      style: TextStyle(fontSize: 12, color: c.textDim)),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),

          // المكتبة (كتب PDF)
          GhurbaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BooksScreen()),
            ),
            child: ltr(Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.cardBorder),
                  ),
                  child: Icon(Icons.local_library_outlined, color: c.gold),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('المكتبة', 'Library'),
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: c.goldLight)),
                      Text(tr('كتب PDF — قراءة وتحميل',
                          'PDF books — read & download'),
                          style:
                              TextStyle(fontSize: 13, color: c.textDim)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left, color: c.gold),
              ],
            )),
          ),
          const SizedBox(height: 12),

          // حصن المسلم كاملاً
          GhurbaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HisnScreen()),
            ),
            child: ltr(Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.cardBorder),
                  ),
                  child:
                      Icon(Icons.auto_stories_outlined, color: c.gold),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('حصن المسلم كاملاً', 'Full Hisn al-Muslim'),
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: c.goldLight)),
                      Text('١٣٢ باباً بالنص والصوت',
                          style:
                              TextStyle(fontSize: 13, color: c.textDim)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left, color: c.gold),
              ],
            )),
          ),
          const SizedBox(height: 12),

          // أسماء الله الحسنى
          GhurbaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AsmaScreen()),
            ),
            child: ltr(Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.cardBorder),
                  ),
                  child: Text('٩٩',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: c.gold)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('أسماء الله الحسنى', '99 Names of Allah'),
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: c.goldLight)),
                      Text('من أحصاها دخل الجنة',
                          style:
                              TextStyle(fontSize: 13, color: c.textDim)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left, color: c.gold),
              ],
            )),
          ),

          SectionHeader(title: tr('التصنيفات', 'Categories')),
          // الشبكة تُملأ من اليسار كما في التصميم
          ltr(GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemCount: categories.length,
            itemBuilder: (ctx, i) {
              final cat = categories[i];
              return GhurbaCard(
                padding: const EdgeInsets.all(10),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => ZikrCategoryScreen(category: cat)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(cat.icon, color: c.gold, size: 34),
                    const SizedBox(height: 12),
                    Text(
                      cat.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: c.text),
                    ),
                  ],
                ),
              );
            },
          )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// شاشة تصنيف — تصفح الأذكار مع عدّاد التسبيح.
class ZikrCategoryScreen extends ConsumerStatefulWidget {
  final ZikrCategory category;

  const ZikrCategoryScreen({super.key, required this.category});

  @override
  ConsumerState<ZikrCategoryScreen> createState() =>
      _ZikrCategoryScreenState();
}

class _ZikrCategoryScreenState extends ConsumerState<ZikrCategoryScreen> {
  final PageController _pager = PageController();
  int _page = 0;
  int _done = 0;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  void _tapCounter(Zikr zikr) {
    HapticFeedback.lightImpact();
    ref.read(appPrefsProvider).addTasbih(1); // إحصائية التسبيح الكلية
    setState(() => _done++);
    if (_done >= zikr.count) {
      // اكتمل الذكر — ننتقل للتالي تلقائياً.
      if (_page + 1 < widget.category.items.length) {
        Future.delayed(const Duration(milliseconds: 350), () {
          if (mounted) {
            _pager.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut);
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final favorites = ref.watch(favoritesProvider);
    final items = widget.category.items;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.title,
            style: GoogleFonts.amiri(
                fontSize: 22, fontWeight: FontWeight.bold, color: c.gold)),
      ),
      bottomNavigationBar: const SafeArea(child: MiniPlayer()),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_page + 1) / items.length,
                minHeight: 6,
                backgroundColor: c.card,
                color: c.green,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('${arabicDigits(_page + 1)} من ${arabicDigits(items.length)}',
              style: TextStyle(fontSize: 12, color: c.textDim)),
          Expanded(
            child: PageView.builder(
              controller: _pager,
              itemCount: items.length,
              onPageChanged: (i) => setState(() {
                _page = i;
                _done = 0;
              }),
              itemBuilder: (ctx, i) {
                final zikr = items[i];
                final remaining = (zikr.count - _done).clamp(0, zikr.count);
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      GhurbaCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(zikr.text,
                                style: quranStyle(context,
                                    size: 23, height: 1.9)),
                            const SizedBox(height: 12),
                            Text(zikr.source,
                                style: TextStyle(
                                    fontSize: 12, color: c.goldLight)),
                            if (zikr.note != null) ...[
                              const SizedBox(height: 8),
                              Text(zikr.note!,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: c.textDim,
                                      height: 1.6)),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                if (zikr.audioUrl != null)
                                  IconButton(
                                    tooltip: 'استمع للذكر',
                                    icon: Icon(Icons.headphones_outlined,
                                        color: c.green),
                                    onPressed: () => playZikr(
                                        context, ref, zikr,
                                        title: widget.category.title),
                                  ),
                                IconButton(
                                  tooltip: 'مشاركة كصورة',
                                  icon: Icon(Icons.image_outlined,
                                      color: c.gold),
                                  onPressed: () => showShareCardDialog(
                                      context,
                                      text: zikr.text,
                                      caption: zikr.source),
                                ),
                                IconButton(
                                  icon: Icon(
                                    favorites.contains(zikr.id)
                                        ? Icons.favorite
                                        : Icons.favorite_outline,
                                    color: c.gold,
                                  ),
                                  onPressed: () => ref
                                      .read(favoritesProvider.notifier)
                                      .toggle(zikr.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // عدّاد التسبيح
                      GestureDetector(
                        onTap: i == _page ? () => _tapCounter(zikr) : null,
                        child: Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [c.card, c.surface],
                            ),
                            border: Border.all(
                                color: remaining == 0 ? c.green : c.gold,
                                width: 2),
                          ),
                          alignment: Alignment.center,
                          child: remaining == 0
                              ? Icon(Icons.check,
                                  size: 48, color: c.green)
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(arabicDigits(remaining),
                                        style: TextStyle(
                                            fontSize: 36,
                                            fontWeight: FontWeight.bold,
                                            color: c.goldLight)),
                                    Text(tr('اضغط للتسبيح', 'Tap to count'),
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: c.textDim)),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('${tr('التكرار', 'Repeat')}: ${arabicDigits(zikr.count)}',
                          style:
                              TextStyle(fontSize: 12, color: c.textDim)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// المفضلة.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final favorites = ref.watch(favoritesProvider);
    final all = allAdhkarById();
    final items =
        favorites.map((id) => all[id]).whereType<Zikr>().toList();

    return Scaffold(
      appBar: AppBar(title: Text(tr('المفضلة', 'Favorites'))),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_outline, size: 56, color: c.textDim),
                  const SizedBox(height: 12),
                  Text('لا أدعية محفوظة بعد',
                      style: TextStyle(color: c.text)),
                  Text('اضغط ♡ على أي ذكر لحفظه هنا',
                      style: TextStyle(fontSize: 12, color: c.textDim)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final zikr = items[i];
                return GhurbaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(zikr.text,
                          style:
                              quranStyle(context, size: 20, height: 1.8)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(zikr.source,
                                style: TextStyle(
                                    fontSize: 12, color: c.goldLight)),
                          ),
                          IconButton(
                            icon: Icon(Icons.favorite, color: c.gold),
                            onPressed: () => ref
                                .read(favoritesProvider.notifier)
                                .toggle(zikr.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

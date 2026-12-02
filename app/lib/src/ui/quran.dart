import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/surahs.dart';
import '../l10n.dart';
import '../prefs.dart';
import '../services/khatmah.dart';
import '../services/prayer.dart';
import '../services/quran_api.dart';
import '../theme.dart';
import 'mushaf.dart';
import 'reader.dart';
import 'widgets.dart';

/// ورقة إنشاء/إدارة خطة الختمة.
void showKhatmahSheet(BuildContext context, WidgetRef ref) {
  final c = context.gc;
  final prefs = ref.read(appPrefsProvider);
  final active = ref.read(khatmahProvider);
  var days = 30;
  var fromCurrent = true;

  showModalBottomSheet(
    context: context,
    backgroundColor: c.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final startPage =
            fromCurrent ? ref.read(mushafPageProvider) : 1;
        final perDay =
            ((kMushafPages - startPage + 1) / days).ceil();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text('🎯 خطة الختمة',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: c.goldLight)),
                ),
                const SizedBox(height: 16),
                if (active != null) ...[
                  Text(
                    'خطتك الحالية: ختمة في ${arabicDigits(active.days)} يوماً — اليوم ${arabicDigits(active.dayIndex)}، ورد اليوم ص ${arabicDigits(active.wirdStart)}–${arabicDigits(active.wirdEnd)}',
                    style: TextStyle(color: c.text, height: 1.8),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      onPressed: () async {
                        await prefs.cancelKhatmah();
                        ref
                            .read(khatmahVersionProvider.notifier)
                            .bump();
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      icon: Icon(Icons.close, color: c.danger, size: 18),
                      label: Text('إلغاء الخطة',
                          style: TextStyle(color: c.danger)),
                    ),
                  ),
                  const Divider(height: 24),
                  Text('أو ابدأ خطة جديدة:',
                      style: TextStyle(fontSize: 13, color: c.textDim)),
                  const SizedBox(height: 8),
                ],
                Text('أختم القرآن في:',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: c.text)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final d in [30, 60, 90, 120])
                      ChoiceChip(
                        label: Text('${arabicDigits(d)} يوماً'),
                        selected: days == d,
                        selectedColor: c.card,
                        labelStyle: TextStyle(
                            color:
                                days == d ? c.goldLight : c.textDim),
                        side: BorderSide(
                            color: days == d ? c.gold : c.cardBorder),
                        onSelected: (_) => setSheet(() => days = d),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('أبدأ من موضعي الحالي (ص ${arabicDigits(ref.read(mushafPageProvider))})',
                      style: TextStyle(fontSize: 14, color: c.text)),
                  subtitle: Text(
                      fromCurrent
                          ? 'وردك اليومي: ${arabicDigits(perDay)} صفحات'
                          : 'من الفاتحة — وردك اليومي: ${arabicDigits(perDay)} صفحات',
                      style: TextStyle(fontSize: 12, color: c.green)),
                  value: fromCurrent,
                  onChanged: (v) => setSheet(() => fromCurrent = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: c.gold,
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      await prefs.startKhatmah(days, startPage);
                      if (!fromCurrent) {
                        ref.read(mushafPageProvider.notifier).set(1);
                      }
                      ref.read(khatmahVersionProvider.notifier).bump();
                      // إعادة الجدولة لإضافة تذكير الورد اليومي.
                      ref.invalidate(prayerInfoProvider);
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'بدأت خطتك: ${arabicDigits(perDay)} صفحات يومياً — وفقك الله 🌙')),
                        );
                      }
                    },
                    child: const Text('ابدأ الخطة',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A1410))),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

void openReader(BuildContext context, int surah, {int? scrollToAyah}) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => ReaderScreen(surah: surah, scrollToAyah: scrollToAyah),
  ));
}

class QuranScreen extends ConsumerStatefulWidget {
  const QuranScreen({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  String _query = '';
  String _filter = 'all'; // all | makki | madani
  final FocusNode _searchFocus = FocusNode();

  static const _suggested = [18, 36, 55, 67];

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  List<Surah> get _filtered {
    var list = kSurahs.toList();
    if (_filter == 'makki') list = list.where((s) => s.makki).toList();
    if (_filter == 'madani') list = list.where((s) => !s.makki).toList();
    if (_query.trim().isNotEmpty) {
      final q = _query.trim();
      list = list
          .where((s) =>
              s.name.contains(q) ||
              s.number.toString() == q ||
              arabicDigits(s.number) == q)
          .toList();
    }
    return list;
  }

  void _showJuzSheet() {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: kJuzStarts.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (ctx, i) {
          final j = kJuzStarts[i];
          final surahName =
              kSurahs.firstWhere((s) => s.number == j.surah).name;
          return ListTile(
            leading: CalligraphyCircle(text: arabicDigits(j.juz), size: 44),
            title: Text('الجزء ${arabicDigits(j.juz)}',
                style: TextStyle(color: c.text)),
            subtitle: Text('يبدأ من سورة $surahName · الآية ${arabicDigits(j.ayah)}',
                style: TextStyle(color: c.textDim, fontSize: 12)),
            onTap: () {
              Navigator.pop(ctx);
              openReader(context, j.surah, scrollToAyah: j.ayah);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final lastRead = ref.watch(lastReadProvider);
    final progress = readingProgress(lastRead.surah, lastRead.ayah);
    final lastSurahName =
        kSurahs.firstWhere((s) => s.number == lastRead.surah).name;

    return Scaffold(
      appBar: ghurbaAppBar(
        context,
        rightIcon: Icons.search,
        onSettings: () => _searchFocus.requestFocus(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // عنوان بزخرفتين جانبيتين — كما في التصميم
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome, size: 14, color: c.cardBorder),
              const SizedBox(width: 14),
              Text('القرآن',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: c.gold)),
              const SizedBox(width: 14),
              Icon(Icons.auto_awesome, size: 14, color: c.cardBorder),
            ],
          ),
          const SizedBox(height: 12),

          // بطاقة البداية — المصحف يساراً والمسجد يميناً كما في التصميم
          GhurbaCard(
            padding: EdgeInsets.zero,
            child: SizedBox(
              height: 200,
              child: Stack(
                fit: StackFit.expand,
                children: [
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
                      child: Image.asset('assets/art/bg_card_mosque.png',
                          fit: BoxFit.cover, width: 210),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(120, 20, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ابدأ رحلتك مع القرآن',
                            style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: c.text)),
                        const SizedBox(height: 4),
                        Text('نوّر قلبك واهتدِ به في كل يوم',
                            style: TextStyle(
                                fontSize: 13, color: c.textDim)),
                        const Spacer(),
                        Row(
                          children: [
                            Text(
                                '${arabicDigits((progress * 100).round())}٪',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: c.green)),
                            const SizedBox(width: 8),
                            Text('تقدمك في القراءة',
                                style: TextStyle(
                                    fontSize: 12, color: c.textDim)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: c.surface,
                            color: c.green,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // خطة الختمة
          Consumer(builder: (ctx, kRef, _) {
            final plan = kRef.watch(khatmahProvider);
            return GhurbaCard(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              onTap: () => showKhatmahSheet(context, ref),
              child: Row(
                children: [
                  Text('🎯', style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: plan == null
                        ? Text('ابدأ خطة ختمة — ورد يومي يحسب لك تلقائياً',
                            style:
                                TextStyle(fontSize: 13.5, color: c.text))
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plan.finished
                                    ? 'أتممت الختمة! تقبل الله 🎉'
                                    : 'ورد اليوم: ص ${arabicDigits(plan.wirdStart)}–${arabicDigits(plan.wirdEnd)} · اليوم ${arabicDigits(plan.dayIndex)} من ${arabicDigits(plan.days)}',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: c.text),
                              ),
                              const SizedBox(height: 5),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: plan.todayProgress,
                                  minHeight: 5,
                                  backgroundColor: c.surface,
                                  color: plan.todayProgress >= 1
                                      ? c.green
                                      : c.gold,
                                ),
                              ),
                            ],
                          ),
                  ),
                  Icon(Icons.chevron_left, color: c.gold),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),

          // البحث — الأيقونة يساراً كما في التصميم
          TextField(
            focusNode: _searchFocus,
            onChanged: (v) => setState(() => _query = v),
            style: TextStyle(color: c.text),
            decoration: InputDecoration(
              hintText: 'ابحث عن سورة أو آية...',
              hintStyle: TextStyle(color: c.textDim),
              prefixIcon: Icon(Icons.search, color: c.textDim),
              filled: true,
              fillColor: c.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: c.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: c.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: c.gold),
              ),
            ),
          ),

          // البحث في نص الآيات (من النص المضمّن — يعمل دون اتصال)
          if (_query.trim().length >= 3)
            FutureBuilder<List<AyahHit>>(
              future: QuranApi.searchAyahs(_query),
              builder: (context, snap) {
                final hits = snap.data ?? const <AyahHit>[];
                if (hits.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                        title: tr('نتائج في الآيات', 'Results in verses')),
                    for (final hit in hits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GhurbaCard(
                          padding: const EdgeInsets.all(12),
                          onTap: () => openReader(context, hit.surah,
                              scrollToAyah: hit.ayah),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hit.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: quranStyle(context,
                                    size: 17, height: 1.8),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'سورة ${kSurahs[hit.surah - 1].name} · الآية ${arabicDigits(hit.ayah)}',
                                style: TextStyle(
                                    fontSize: 12, color: c.goldLight),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),

          SectionHeader(title: tr('السور المقترحة', 'Suggested Surahs')),
          SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _suggested.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (ctx, i) {
                final s =
                    kSurahs.firstWhere((x) => x.number == _suggested[i]);
                return SizedBox(
                  width: 140,
                  child: GhurbaCard(
                    onTap: () => openReader(context, s.number),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CalligraphyCircle(text: s.name, size: 72),
                        const SizedBox(height: 8),
                        Text('سورة ${s.name}',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: c.text)),
                        Text(s.type,
                            style: TextStyle(
                                fontSize: 12, color: c.textDim)),
                        const SizedBox(height: 6),
                        Divider(height: 1, color: c.cardBorder),
                        const SizedBox(height: 6),
                        ltr(Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.menu_book,
                                size: 14, color: c.goldLight),
                            const SizedBox(width: 6),
                            Text('${arabicDigits(s.ayahs)} آية',
                                style: TextStyle(
                                    fontSize: 12, color: c.goldLight)),
                          ],
                        )),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          SectionHeader(title: tr('آخر قراءة', 'Last Read')),
          GhurbaCard(
            onTap: () => openReader(context, lastRead.surah,
                scrollToAyah: lastRead.ayah),
            child: ltr(Row(
              children: [
                const CalligraphyCircle(text: '📖', size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          'سورة $lastSurahName · الآية ${arabicDigits(lastRead.ayah)}',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: c.text)),
                      Text('واصل من حيث توقفت',
                          style: TextStyle(fontSize: 12, color: c.textDim)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.gold),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_left, size: 18, color: c.gold),
                      Text('متابعة القراءة',
                          style:
                              TextStyle(fontSize: 12, color: c.goldLight)),
                    ],
                  ),
                ),
              ],
            )),
          ),
          const SizedBox(height: 16),

          // الفلاتر — بأيقوناتها وترتيبها كما في التصميم
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'الكل',
                  icon: Icons.grid_view,
                  selected: _filter == 'all',
                  onTap: () => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'مكية',
                  emoji: '🕋',
                  selected: _filter == 'makki',
                  onTap: () => setState(() => _filter = 'makki'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'مدنية',
                  emoji: '🕌',
                  selected: _filter == 'madani',
                  onTap: () => setState(() => _filter = 'madani'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'الصفحات',
                  icon: Icons.menu_book,
                  selected: false,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const MushafScreen()),
                  ),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'الأجزاء',
                  icon: Icons.auto_awesome,
                  selected: false,
                  onTap: _showJuzSheet,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // قائمة السور
          for (final s in _filtered)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GhurbaCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                onTap: () => openReader(context, s.number),
                child: Row(
                  children: [
                    CalligraphyCircle(text: arabicDigits(s.number), size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('سورة ${s.name}',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: c.text)),
                          Text('${s.type} · ${arabicDigits(s.ayahs)} آية',
                              style: TextStyle(
                                  fontSize: 12, color: c.textDim)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_left, color: c.textDim),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? emoji;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.card : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? c.gold : c.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon,
                  size: 15, color: selected ? c.goldLight : c.textDim)
            else if (emoji != null)
              Text(emoji!, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    color: selected ? c.goldLight : c.textDim,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/surahs.dart';
import '../prefs.dart';
import '../services/mushaf_cache.dart';
import '../services/quran_api.dart';
import '../theme.dart';

/// المصحف صفحة-بصفحة — صور طبعة مجمع الملك فهد (604 صفحات).
class MushafScreen extends ConsumerStatefulWidget {
  final int? initialPage;

  const MushafScreen({super.key, this.initialPage});

  @override
  ConsumerState<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends ConsumerState<MushafScreen> {
  late PageController _controller;
  late int _page;
  bool _chromeVisible = true;

  /// وضع النص الحاد: نص المصحف بدل صورة الصفحة (تكبير بلا تشوش).
  bool _textMode = false;

  @override
  void initState() {
    super.initState();
    _page = (widget.initialPage ??
            ref.read(appPrefsProvider).lastMushafPage)
        .clamp(1, kMushafPages);
    // اتجاه المصحف: الصفحة الأولى في أقصى اليمين — PageView مع RTL يتكفل بذلك.
    _controller = PageController(initialPage: _page - 1);
  }

  @override
  void dispose() {
    ref.read(appPrefsProvider).setLastMushafPage(_page);
    _controller.dispose();
    super.dispose();
  }

  void _jumpTo(int page) {
    _controller.jumpToPage(page.clamp(1, kMushafPages) - 1);
  }

  /// تحميل صفحات المصحف كلها (604) للتصفح دون اتصال.
  Future<void> _downloadAll() async {
    final c = context.gc;
    final (already, _) = await MushafCache.cacheStats();
    if (!mounted) return;
    var cancelled = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text('تحميل المصحف كاملاً', style: TextStyle(color: c.text)),
        content: Text(
          'سيُحمَّل ${arabicDigits(kMushafPages - already)} صفحة متبقية (≈${arabicDigits(((kMushafPages - already) * 0.09).round())} م.ب) لتتصفح المصحف دون إنترنت.\nيفضّل الاتصال بشبكة Wi-Fi.',
          style: TextStyle(color: c.textDim, height: 1.7),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('إلغاء', style: TextStyle(color: c.textDim)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('تحميل', style: TextStyle(color: c.gold)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    var done = already;
    var failed = 0;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) {
          // حلقة التحميل تعمل مرة واحدة فقط.
          if (done == already && failed == 0) {
            () async {
              for (var p = 1; p <= kMushafPages; p++) {
                if (cancelled) return;
                try {
                  await MushafCache.pageFile(p);
                  done++;
                } catch (_) {
                  failed++;
                }
                if (done % 5 == 0 || done + failed >= kMushafPages) {
                  try {
                    setDialog(() {});
                  } catch (_) {}
                }
              }
              if (ctx.mounted && !cancelled) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(failed == 0
                      ? 'اكتمل تحميل المصحف كاملاً ✓ يعمل الآن دون اتصال'
                      : 'اكتمل مع تعذر ${arabicDigits(failed)} صفحة — أعد المحاولة لاحقاً'),
                ));
              }
            }();
          }
          return AlertDialog(
            backgroundColor: c.surface,
            title: Text('جارٍ تحميل المصحف…',
                style: TextStyle(fontSize: 16, color: c.text)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: done / kMushafPages,
                    minHeight: 8,
                    backgroundColor: c.card,
                    color: c.gold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                    '${arabicDigits(done)} من ${arabicDigits(kMushafPages)} صفحة',
                    style: TextStyle(fontSize: 13, color: c.textDim)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  cancelled = true;
                  Navigator.pop(ctx);
                },
                child:
                    Text('إيقاف', style: TextStyle(color: c.danger)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showJumpSheet() {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DefaultTabController(
        length: 2,
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.6,
          child: Column(
            children: [
              TabBar(
                labelColor: c.gold,
                unselectedLabelColor: c.textDim,
                indicatorColor: c.gold,
                tabs: const [Tab(text: 'السور'), Tab(text: 'الأجزاء')],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    ListView.builder(
                      itemCount: kSurahs.length,
                      itemBuilder: (ctx, i) {
                        final s = kSurahs[i];
                        return ListTile(
                          dense: true,
                          leading: Text(arabicDigits(s.number),
                              style: TextStyle(
                                  fontSize: 14, color: c.goldLight)),
                          title: Text('سورة ${s.name}',
                              style: TextStyle(color: c.text)),
                          trailing: Text(
                              'ص ${arabicDigits(kSurahStartPages[i])}',
                              style: TextStyle(
                                  fontSize: 12, color: c.textDim)),
                          onTap: () {
                            Navigator.pop(ctx);
                            _jumpTo(kSurahStartPages[i]);
                          },
                        );
                      },
                    ),
                    ListView.builder(
                      itemCount: kJuzStartPages.length,
                      itemBuilder: (ctx, i) => ListTile(
                        dense: true,
                        title: Text('الجزء ${arabicDigits(i + 1)}',
                            style: TextStyle(color: c.text)),
                        trailing: Text(
                            'ص ${arabicDigits(kJuzStartPages[i])}',
                            style: TextStyle(
                                fontSize: 12, color: c.textDim)),
                        onTap: () {
                          Navigator.pop(ctx);
                          _jumpTo(kJuzStartPages[i]);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final surah = surahOfPage(_page);
    final juz = juzOfPage(_page);

    return Scaffold(
      // خلفية فاتحة تناسب صفحات المصحف المطبوعة.
      backgroundColor: const Color(0xFFFBF7EC),
      appBar: _chromeVisible
          ? AppBar(
              backgroundColor: c.bg,
              title: Column(
                children: [
                  Text('سورة ${surah.name}',
                      style: GoogleFonts.amiri(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: c.gold)),
                  Text(
                      'الجزء ${arabicDigits(juz)} · صفحة ${arabicDigits(_page)} من ${arabicDigits(kMushafPages)}',
                      style: TextStyle(fontSize: 11, color: c.textDim)),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: _textMode
                      ? 'عرض صورة الصفحة'
                      : 'وضع النص الحاد',
                  icon: Icon(
                      _textMode
                          ? Icons.image_outlined
                          : Icons.text_fields,
                      color: c.gold),
                  onPressed: () =>
                      setState(() => _textMode = !_textMode),
                ),
                IconButton(
                  tooltip: 'تحميل المصحف كاملاً',
                  icon: Icon(Icons.download_outlined, color: c.gold),
                  onPressed: _downloadAll,
                ),
                IconButton(
                  tooltip: 'الانتقال إلى سورة أو جزء',
                  icon: Icon(Icons.list_alt, color: c.gold),
                  onPressed: _showJumpSheet,
                ),
              ],
            )
          : null,
      body: GestureDetector(
        onTap: () => setState(() => _chromeVisible = !_chromeVisible),
        child: PageView.builder(
          controller: _controller,
          itemCount: kMushafPages,
          onPageChanged: (i) {
            setState(() => _page = i + 1);
            // يحدّث موضع الختمة والتفضيلات معاً.
            ref.read(mushafPageProvider.notifier).set(_page);
            MushafCache.prefetch(_page);
          },
          itemBuilder: (ctx, i) => _textMode
              ? _MushafTextPage(page: i + 1)
              : _MushafPage(page: i + 1),
        ),
      ),
    );
  }
}

/// وضع النص الحاد — نص الصفحة بخط المستخدم المختار، قابل للتكبير بلا تشوش.
class _MushafTextPage extends StatelessWidget {
  final int page;

  const _MushafTextPage({required this.page});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF2B2417);
    const gold = Color(0xFFA8861D);
    return FutureBuilder<List<PageAyah>>(
      future: fetchMushafPageText(page),
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(
            child: Text('تعذر تحميل نص الصفحة — تحقق من الاتصال',
                style: TextStyle(color: Colors.brown)),
          );
        }
        final ayahs = snap.data;
        if (ayahs == null) {
          return const Center(
              child: CircularProgressIndicator(color: gold));
        }

        // نبني فقرات متصلة مع فواصل عناوين السور.
        final children = <Widget>[];
        var currentSurah = -1;
        var spans = <InlineSpan>[];

        void flush() {
          if (spans.isEmpty) return;
          children.add(Text.rich(
            TextSpan(children: List.of(spans)),
            textAlign: TextAlign.justify,
            style: quranStyle(context, size: 23, height: 2.1, color: ink),
          ));
          spans = [];
        }

        for (final a in ayahs) {
          if (a.surah != currentSurah) {
            flush();
            currentSurah = a.surah;
            if (a.ayah == 1) {
              children.add(Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: gold),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        a.surahName,
                        textAlign: TextAlign.center,
                        style: quranStyle(context,
                            size: 22, height: 1.4, color: gold),
                      ),
                    ),
                    if (a.surah != 1 && a.surah != 9)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                          style: quranStyle(context,
                              size: 21, height: 1.5, color: ink),
                        ),
                      ),
                  ],
                ),
              ));
            }
          }
          final clean = stripBasmala(a.text, a.surah, a.ayah);
          spans.add(TextSpan(text: clean));
          spans.add(TextSpan(
            text: ' ﴿${arabicDigits(a.ayah)}﴾ ',
            style:
                quranStyle(context, size: 17, height: 2.1, color: gold),
          ));
        }
        flush();

        children.add(Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Center(
            child: Text(arabicDigits(page),
                style: const TextStyle(fontSize: 13, color: gold)),
          ),
        ));

        return InteractiveViewer(
          maxScale: 4,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        );
      },
    );
  }
}

class _MushafPage extends StatelessWidget {
  final int page;

  const _MushafPage({required this.page});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File>(
      future: MushafCache.pageFile(page),
      builder: (context, snap) {
        if (snap.hasError) {
          // تعذّر جلب صورة الصفحة (غالباً دون اتصال) — نعرض نص الصفحة
          // المضمّن تلقائياً بدل رسالة خطأ، فالمصحف يعمل دائماً.
          return _MushafTextPage(page: page);
        }
        if (!snap.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFA8861D)),
          );
        }
        return InteractiveViewer(
          maxScale: 4,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Image.file(
                snap.data!,
                fit: BoxFit.contain,
                width: double.infinity,
              ),
            ),
          ),
        );
      },
    );
  }
}

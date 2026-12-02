import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../data/surahs.dart';
import '../prefs.dart';
import '../services/mp3quran.dart';
import '../services/player.dart';
import '../services/quran_api.dart';
import '../theme.dart';
import 'share_ayah.dart';
import 'widgets.dart';

/// شاشة قراءة السورة — مطابقة للتصميم: بطاقة لكل آية مع تفسيرها الميسر،
/// وضع التركيز، وشريط أدوات سفلي (تفسير، استماع، حفظ، مشاركة).
class ReaderScreen extends ConsumerStatefulWidget {
  final int surah;
  final int? scrollToAyah;

  const ReaderScreen({super.key, required this.surah, this.scrollToAyah});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  final ItemScrollController _scroll = ItemScrollController();
  final ItemPositionsListener _positions = ItemPositionsListener.create();
  double _fontSize = 24;
  bool _showTafsir = true;

  // تظليل الآية المتلوة أثناء الاستماع
  List<(int, int)>? _timing;
  StreamSubscription<Duration>? _posSub;
  int? _highlight;

  @override
  void dispose() {
    _posSub?.cancel();
    super.dispose();
  }

  void _onPosition(Duration pos) {
    final timing = _timing;
    if (timing == null || timing.isEmpty || !mounted) return;
    // توقف التظليل إن انتقل المشغل لسورة أخرى.
    final current = ref.read(playerProvider).current;
    if (current?.surah != widget.surah) {
      if (_highlight != null) setState(() => _highlight = null);
      return;
    }
    final ms = pos.inMilliseconds;
    int? ayah;
    for (final (a, start) in timing) {
      if (ms >= start) {
        ayah = a;
      } else {
        break;
      }
    }
    if (ayah != null && ayah >= 1 && ayah != _highlight) {
      setState(() => _highlight = ayah);
      final index = ayah - 1 + (_hasBasmala ? 1 : 0);
      try {
        _scroll.scrollTo(
          index: index,
          duration: const Duration(milliseconds: 450),
          alignment: 0.15,
        );
      } catch (_) {}
    }
  }

  Surah get _meta => kSurahs.firstWhere((s) => s.number == widget.surah);

  bool get _hasBasmala => widget.surah != 1 && widget.surah != 9;

  /// أول آية ظاهرة حالياً (لأزرار الحفظ والمشاركة).
  int _topVisibleAyah() {
    final positions = _positions.itemPositions.value;
    if (positions.isEmpty) return widget.scrollToAyah ?? 1;
    final top = positions
        .where((p) => p.itemTrailingEdge > 0)
        .map((p) => p.index)
        .fold<int>(1 << 20, (a, b) => a < b ? a : b);
    final ayah = top - (_hasBasmala ? 1 : 0) + 1;
    return ayah.clamp(1, _meta.ayahs);
  }

  Future<void> _listen() async {
    final c = context.gc;
    try {
      final reciters = await Mp3QuranApi.fetchReciters();
      final favorite = ref.read(favoriteReciterProvider);
      final reciter = findReciterFor(reciters, favorite,
              requiredSurahs: [widget.surah]) ??
          findReciterFor(reciters, 'مشاري',
              requiredSurahs: [widget.surah]) ??
          reciters.firstWhere(
            (r) =>
                r.defaultMoshaf != null &&
                r.defaultMoshaf!.surahs.contains(widget.surah),
          );
      final moshaf = reciter.defaultMoshaf!;
      await ref.read(playerProvider.notifier).playQueue([
        Track(
          url: moshaf.audioUrl(widget.surah),
          title: 'سورة ${_meta.name}',
          subtitle: reciter.name,
          moshafId: moshaf.id,
          surah: widget.surah,
        ),
      ]);
      // تفعيل تظليل الآية المتلوة إن توفرت التوقيتات لهذا المصحف.
      _timing = await fetchAyatTiming(moshaf.id, widget.surah);
      _posSub?.cancel();
      if (_timing!.isNotEmpty) {
        _posSub = ref
            .read(playerProvider.notifier)
            .player
            .positionStream
            .listen(_onPosition);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('تعذر تشغيل التلاوة — تحقق من الاتصال',
            style: TextStyle(color: c.text)),
      ));
    }
  }

  void _saveHere() {
    final ayah = _topVisibleAyah();
    ref.read(lastReadProvider.notifier).set(widget.surah, ayah);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          'تم حفظ الموضع: سورة ${_meta.name} · الآية ${arabicDigits(ayah)}'),
    ));
  }

  void _share(SurahText? data) {
    final ayahNum = _topVisibleAyah();
    var text = 'سورة ${_meta.name} — تطبيق غرباء';
    if (data != null) {
      final match =
          data.ayahs.where((a) => a.numberInSurah == ayahNum).toList();
      if (match.isNotEmpty) {
        final clean =
            stripBasmala(match.first.text, widget.surah, ayahNum);
        text =
            '$clean ﴿${arabicDigits(ayahNum)}﴾\nسورة ${_meta.name} — تطبيق غرباء';
      }
    }
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نُسخ النص — شاركه أينما تحب')));
  }

  void _ayahOptions(AyahText ayah, String cleanText, String? tafsir) {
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
            ListTile(
              leading: Icon(Icons.bookmark_outline, color: c.gold),
              title: Text('حفظ موضع القراءة هنا',
                  style: TextStyle(color: c.text)),
              onTap: () {
                ref
                    .read(lastReadProvider.notifier)
                    .set(widget.surah, ayah.numberInSurah);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(
                      'تم حفظ الموضع: سورة ${_meta.name} · الآية ${arabicDigits(ayah.numberInSurah)}'),
                ));
              },
            ),
            if (tafsir != null)
              ListTile(
                leading: Icon(Icons.menu_book_outlined, color: c.gold),
                title: Text('التفسير الميسر',
                    style: TextStyle(color: c.text)),
                onTap: () {
                  Navigator.pop(ctx);
                  _showTafsirSheet(ayah, tafsir);
                },
              ),
            ListTile(
              leading: Icon(Icons.repeat, color: c.green),
              title: Text('تكرار الآية للحفظ',
                  style: TextStyle(color: c.text)),
              subtitle: Text('بصوت مشاري العفاسي — آية بآية',
                  style: TextStyle(fontSize: 11, color: c.textDim)),
              onTap: () {
                Navigator.pop(ctx);
                _repeatForMemorization(ayah);
              },
            ),
            ListTile(
              leading: Icon(Icons.image_outlined, color: c.goldLight),
              title: Text('مشاركة كصورة ✨',
                  style: TextStyle(color: c.text)),
              onTap: () {
                Navigator.pop(ctx);
                showAyahShareDialog(
                  context,
                  surahName: _meta.name,
                  ayahNumber: ayah.numberInSurah,
                  text: cleanText,
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.copy_outlined, color: c.gold),
              title: Text('نسخ الآية', style: TextStyle(color: c.text)),
              onTap: () {
                Clipboard.setData(ClipboardData(
                    text:
                        '$cleanText ﴿${arabicDigits(ayah.numberInSurah)}﴾ — سورة ${_meta.name}'));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ الآية')));
              },
            ),
          ],
        ),
      ),
    );
  }

  /// تشغيل الآية مكررة N مرات — بصوت العفاسي آية-بآية من everyayah.com
  void _repeatForMemorization(AyahText ayah) {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🔁 كم مرة تريد تكرار الآية؟',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: c.text)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  for (final n in [3, 5, 10, 20])
                    ActionChip(
                      backgroundColor: c.card,
                      side: BorderSide(color: c.gold),
                      label: Text('${arabicDigits(n)} مرات',
                          style: TextStyle(color: c.goldLight)),
                      onPressed: () {
                        Navigator.pop(ctx);
                        final url =
                            'https://everyayah.com/data/Alafasy_128kbps/'
                            '${widget.surah.toString().padLeft(3, '0')}'
                            '${ayah.numberInSurah.toString().padLeft(3, '0')}.mp3';
                        ref.read(playerProvider.notifier).playQueue(
                              List.filled(
                                n,
                                Track(
                                  url: url,
                                  title:
                                      'سورة ${_meta.name} · الآية ${arabicDigits(ayah.numberInSurah)}',
                                  subtitle:
                                      'تكرار للحفظ ×${arabicDigits(n)}',
                                ),
                              ),
                            );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text('كرر معه بصوتك — أثبت للحفظ بإذن الله',
                  style: TextStyle(fontSize: 12, color: c.textDim)),
            ],
          ),
        ),
      ),
    );
  }

  void _showTafsirSheet(AyahText ayah, String tafsir) {
    final c = context.gc;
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
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'التفسير الميسر — الآية ${arabicDigits(ayah.numberInSurah)}',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: c.goldLight),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(tafsir,
                      style: TextStyle(
                          fontSize: 16, height: 1.9, color: c.text)),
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
    final surahText = ref.watch(surahTextProvider(widget.surah));
    final tafsirAsync = ref.watch(tafsirProvider(widget.surah));
    final tafsirMap = <int, String>{
      for (final a in tafsirAsync.value?.ayahs ?? const <AyahText>[])
        a.numberInSurah: a.text,
    };

    return Scaffold(
      appBar: ghurbaAppBar(context, onSettings: () {
        // تكبير الخط بالتدوير بين الأحجام
        setState(() {
          _fontSize = _fontSize >= 32 ? 20 : _fontSize + 4;
        });
      }, rightIcon: Icons.text_fields),
      body: Column(
        children: [
          // رأس السورة — كما في التصميم: رجوع يساراً وزخرفة يميناً
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: ltr(Row(
              children: [
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.cardBorder),
                    ),
                    // سهم الرجوع في RTL يشير لليمين
                    child: Icon(Icons.chevron_right,
                        size: 22, color: c.gold),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.auto_awesome,
                              size: 13, color: c.gold),
                          const SizedBox(width: 10),
                          Text('سورة ${_meta.name}',
                              style: GoogleFonts.amiri(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: c.text)),
                          const SizedBox(width: 10),
                          Icon(Icons.auto_awesome,
                              size: 13, color: c.gold),
                        ],
                      ),
                      Text(
                          '${arabicDigits(_meta.ayahs)} آيات · ${_meta.type}',
                          style:
                              TextStyle(fontSize: 12, color: c.textDim)),
                    ],
                  ),
                ),
                ClipOval(
                  child: Image.asset('assets/art/header_mosque.png',
                      width: 62, height: 62, fit: BoxFit.cover),
                ),
              ],
            )),
          ),
          const SizedBox(height: 10),

          // شريط الخيارات: وضع التركيز + تلميح الآية
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.cardBorder),
              ),
              child: ltr(Row(
                children: [
                  Text('🌙', style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text('وضع التركيز',
                      style: TextStyle(fontSize: 12, color: c.goldLight)),
                  Transform.scale(
                    scale: 0.75,
                    child: Switch(
                      value: !_showTafsir,
                      onChanged: (v) =>
                          setState(() => _showTafsir = !v),
                    ),
                  ),
                  const Spacer(),
                  Text('اضغط على الآية لعرض الخيارات',
                      style: TextStyle(fontSize: 11, color: c.textDim)),
                  const SizedBox(width: 6),
                  Icon(Icons.menu_book, size: 15, color: c.goldLight),
                ],
              )),
            ),
          ),
          const SizedBox(height: 6),

          // الآيات
          Expanded(
            child: surahText.when(
              loading: () =>
                  Center(child: CircularProgressIndicator(color: c.gold)),
              error: (e, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off, color: c.textDim, size: 48),
                    const SizedBox(height: 12),
                    Text('تعذر تحميل السورة — تحقق من الاتصال',
                        style: TextStyle(color: c.text)),
                    Text('بعد أول تحميل تُحفظ السورة على جهازك',
                        style:
                            TextStyle(color: c.textDim, fontSize: 12)),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(surahTextProvider(widget.surah)),
                      child: Text('إعادة المحاولة',
                          style: TextStyle(color: c.gold)),
                    ),
                  ],
                ),
              ),
              data: (data) {
                final initialIndex = widget.scrollToAyah == null
                    ? 0
                    : (widget.scrollToAyah! - 1 + (_hasBasmala ? 1 : 0))
                        .clamp(0, data.ayahs.length);

                return ScrollablePositionedList.builder(
                  itemScrollController: _scroll,
                  itemPositionsListener: _positions,
                  initialScrollIndex: initialIndex,
                  padding: const EdgeInsets.all(16),
                  itemCount: data.ayahs.length + (_hasBasmala ? 1 : 0),
                  itemBuilder: (ctx, i) {
                    if (_hasBasmala && i == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: Text(
                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                            style: quranStyle(context,
                                size: _fontSize + 2, color: c.gold),
                          ),
                        ),
                      );
                    }
                    final ayah = data.ayahs[i - (_hasBasmala ? 1 : 0)];
                    final clean = stripBasmala(
                        ayah.text, widget.surah, ayah.numberInSurah);
                    final tafsir = tafsirMap[ayah.numberInSurah];
                    final highlighted =
                        _highlight == ayah.numberInSurah;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GhurbaCard(
                        padding: const EdgeInsets.all(14),
                        borderColor: highlighted ? c.gold : null,
                        onTap: () => _ayahOptions(ayah, clean, tafsir),
                        child: ltr(Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                CalligraphyCircle(
                                    text: arabicDigits(
                                        ayah.numberInSurah),
                                    size: 46),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: Text(
                                      clean,
                                      style: quranStyle(context,
                                          size: _fontSize,
                                          height: 1.9),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_showTafsir && tafsir != null) ...[
                              const SizedBox(height: 10),
                              Divider(height: 1, color: c.cardBorder),
                              const SizedBox(height: 10),
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: Text(
                                  tafsir,
                                  style: TextStyle(
                                      fontSize: 13.5,
                                      height: 1.8,
                                      color: c.textDim),
                                ),
                              ),
                            ],
                          ],
                        )),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // شريط الأدوات السفلي — كما في التصميم
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.cardBorder),
            ),
            child: Row(
              children: [
                _BottomAction(
                  icon: Icons.menu_book,
                  label: 'تفسير',
                  active: _showTafsir,
                  onTap: () =>
                      setState(() => _showTafsir = !_showTafsir),
                ),
                _BottomAction(
                  icon: Icons.headphones_outlined,
                  label: 'استماع',
                  onTap: _listen,
                ),
                _BottomAction(
                  icon: Icons.bookmark_outline,
                  label: 'حفظ',
                  onTap: _saveHere,
                ),
                _BottomAction(
                  icon: Icons.ios_share,
                  label: 'مشاركة',
                  onTap: () => _share(surahText.value),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(child: MiniPlayer()),
    );
  }
}

class _BottomAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const _BottomAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18, color: active ? c.goldLight : c.textDim),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight:
                          active ? FontWeight.bold : FontWeight.normal,
                      color: active ? c.goldLight : c.textDim)),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/fonts.dart';
import '../data/surahs.dart';
import '../theme.dart';

/// قوالب بطاقة المشاركة.
enum ShareTemplate {
  emerald,
  mosque,
  aqsa,
  kaaba,
  greendome,
  mihrab,
  lake,
  sunrise,
  oasis,
  desert,
  purple,
  rosette,
  parchment,
  minimal
}

extension ShareTemplateX on ShareTemplate {
  String get label => switch (this) {
        ShareTemplate.emerald => 'الزمردي',
        ShareTemplate.mosque => 'ليل المسجد',
        ShareTemplate.aqsa => 'الأقصى',
        ShareTemplate.kaaba => 'الكعبة',
        ShareTemplate.greendome => 'القبة الخضراء',
        ShareTemplate.mihrab => 'المحراب',
        ShareTemplate.lake => 'بحيرة الليل',
        ShareTemplate.sunrise => 'الشروق',
        ShareTemplate.oasis => 'واحة النخيل',
        ShareTemplate.desert => 'الصحراء',
        ShareTemplate.purple => 'المنارة',
        ShareTemplate.rosette => 'الوردة',
        ShareTemplate.parchment => 'الرق الذهبي',
        ShareTemplate.minimal => 'بسيط أنيق',
      };

  /// خلفية صورة (إن وُجدت).
  String? get bgAsset => switch (this) {
        ShareTemplate.mosque => 'assets/art/bg_mosque_night.png',
        ShareTemplate.aqsa => 'assets/art/bg_aqsa.png',
        ShareTemplate.kaaba => 'assets/art/bg_kaaba.png',
        ShareTemplate.greendome => 'assets/art/bg_greendome.png',
        ShareTemplate.mihrab => 'assets/art/bg_mihrab.png',
        ShareTemplate.lake => 'assets/art/bg_lake.png',
        ShareTemplate.sunrise => 'assets/art/bg_sunrise.png',
        ShareTemplate.oasis => 'assets/art/bg_oasis.png',
        ShareTemplate.desert => 'assets/art/bg_desert.png',
        ShareTemplate.purple => 'assets/art/bg_purple.png',
        ShareTemplate.rosette => 'assets/art/bg_rosette.png',
        _ => null,
      };

  /// هل النص فاتح على خلفية داكنة؟ (الرق الذهبي وحده فاتح الخلفية)
  bool get lightBg => this == ShareTemplate.parchment;
}

/// ألوان الإطار المتاحة.
const List<(String, Color)> kFrameColors = [
  ('ذهبي', Color(0xFFC9A227)),
  ('أبيض', Color(0xFFEDE7D6)),
  ('أخضر', Color(0xFF6FA57C)),
  ('نحاسي', Color(0xFFB87333)),
  ('فيروزي', Color(0xFF4FB0A5)),
  ('وردي', Color(0xFFC98B9A)),
  ('بلا إطار', Color(0x00000000)),
];

/// نسب المقاس.
enum ShareRatio { square, story }

extension ShareRatioX on ShareRatio {
  String get label => this == ShareRatio.square ? 'مربع' : 'ستوري ٩:١٦';
  double get aspect => this == ShareRatio.square ? 1.0 : 9 / 16;
}

/// مشاركة الآية كبطاقة صورة بهوية غرباء.
Future<void> showAyahShareDialog(
  BuildContext context, {
  required String surahName,
  required int ayahNumber,
  required String text,
}) =>
    showShareCardDialog(context,
        text: text,
        caption: 'سورة $surahName · الآية ${arabicDigits(ayahNumber)}',
        ayahMark: ayahNumber);

/// استوديو المشاركة — اختر قالباً ومقاساً وعاين قبل الحفظ.
Future<void> showShareCardDialog(
  BuildContext context, {
  required String text,
  required String caption,
  int? ayahMark,
}) async {
  await Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _ShareStudio(
      text: ayahMark != null ? '$text ﴿${arabicDigits(ayahMark)}﴾' : text,
      caption: caption,
    ),
  ));
}

class _ShareStudio extends StatefulWidget {
  final String text;
  final String caption;

  const _ShareStudio({required this.text, required this.caption});

  @override
  State<_ShareStudio> createState() => _ShareStudioState();
}

class _ShareStudioState extends State<_ShareStudio> {
  final GlobalKey _boundaryKey = GlobalKey();
  ShareTemplate _template = ShareTemplate.mosque;
  ShareRatio _ratio = ShareRatio.square;
  String _font = 'Amiri';
  Color _frame = const Color(0xFFC9A227);
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      // نمهل إطاراً لاكتمال الرسم قبل الالتقاط.
      await Future.delayed(const Duration(milliseconds: 80));
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      // دقة عالية جداً لصورة حادة (4.0).
      final image = await boundary.toImage(pixelRatio: 4.0);
      final bytes =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/ghurba_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)],
        text: '${widget.caption} — تطبيق غرباء',
      ));
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذرت المشاركة')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Scaffold(
      appBar: AppBar(title: const Text('مشاركة كصورة')),
      body: Column(
        children: [
          // المعاينة الحية
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: AspectRatio(
                  aspectRatio: _ratio.aspect,
                  child: RepaintBoundary(
                    key: _boundaryKey,
                    child: _ShareCard(
                      text: widget.text,
                      caption: widget.caption,
                      template: _template,
                      ratio: _ratio,
                      font: _font,
                      frame: _frame,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // اختيار القالب
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final t in ShareTemplate.values)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(t.label),
                      selected: _template == t,
                      selectedColor: c.card,
                      labelStyle: TextStyle(
                          fontSize: 13,
                          color: _template == t
                              ? c.goldLight
                              : c.textDim),
                      side: BorderSide(
                          color:
                              _template == t ? c.gold : c.cardBorder),
                      onSelected: (_) => setState(() => _template = t),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // اختيار الخط
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final f in kQuranFonts)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text('بسم الله',
                          style: (kFontStyles[f.family]?.call(
                                  fontSize: 14,
                                  color: _font == f.family
                                      ? c.goldLight
                                      : c.textDim)) ??
                              TextStyle(color: c.textDim)),
                      selected: _font == f.family,
                      selectedColor: c.card,
                      side: BorderSide(
                          color:
                              _font == f.family ? c.gold : c.cardBorder),
                      onSelected: (_) =>
                          setState(() => _font = f.family),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // لون الإطار
          SizedBox(
            height: 40,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('الإطار:',
                    style: TextStyle(fontSize: 12, color: c.textDim)),
                const SizedBox(width: 6),
                for (final (name, color) in kFrameColors)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => setState(() => _frame = color),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.a == 0 ? c.surface : color,
                          border: Border.all(
                            color: _frame == color ? c.gold : c.cardBorder,
                            width: _frame == color ? 2.5 : 1,
                          ),
                        ),
                        child: color.a == 0
                            ? Icon(Icons.block,
                                size: 16, color: c.textDim)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // اختيار المقاس
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final r in ShareRatio.values)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: ChoiceChip(
                    avatar: Icon(
                        r == ShareRatio.square
                            ? Icons.crop_square
                            : Icons.crop_portrait,
                        size: 16,
                        color:
                            _ratio == r ? c.goldLight : c.textDim),
                    label: Text(r.label),
                    selected: _ratio == r,
                    selectedColor: c.card,
                    labelStyle: TextStyle(
                        fontSize: 13,
                        color: _ratio == r ? c.goldLight : c.textDim),
                    side: BorderSide(
                        color: _ratio == r ? c.gold : c.cardBorder),
                    onSelected: (_) => setState(() => _ratio = r),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // زر المشاركة داخل SafeArea حتى لا يتداخل مع أزرار النظام
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: c.gold,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _busy ? null : _share,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF0A1410)))
                      : const Icon(Icons.ios_share,
                          size: 18, color: Color(0xFF0A1410)),
                  label: const Text('مشاركة',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0A1410))),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// البطاقة نفسها — تتكيّف حسب القالب والمقاس.
class _ShareCard extends StatelessWidget {
  final String text;
  final String caption;
  final ShareTemplate template;
  final ShareRatio ratio;
  final String font;
  final Color frame;

  const _ShareCard({
    required this.text,
    required this.caption,
    required this.template,
    required this.ratio,
    required this.font,
    required this.frame,
  });

  /// حد البطاقة باللون المختار (شفاف = بلا إطار).
  BoxBorder? get _frameBorder =>
      frame.a == 0 ? null : Border.all(color: frame, width: 1.6);

  TextStyle _quran({required double size, required Color color}) {
    final b = kFontStyles[font];
    if (b != null) return b(fontSize: size, height: 2.0, color: color);
    return GoogleFonts.amiri(fontSize: size, height: 2.0, color: color);
  }

  // ألوان كل قالب: (نص، ثانوي، حد، توقيع)
  bool get _isLight => template == ShareTemplate.parchment;

  Color get _textColor =>
      _isLight ? const Color(0xFF241E12) : const Color(0xFFEDE7D6);
  Color get _accent =>
      _isLight ? const Color(0xFF8A6D14) : const Color(0xFFE3C567);
  Color get _gold => const Color(0xFFC9A227);

  @override
  Widget build(BuildContext context) {
    final story = ratio == ShareRatio.story;
    final quranSize = story ? 26.0 : 23.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _background(),
          // إطار زخرفي للرق
          if (template == ShareTemplate.parchment)
            Padding(
              padding: const EdgeInsets.all(14),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                      color: const Color(0x998A6D14), width: 1),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: 28, vertical: story ? 60 : 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (template != ShareTemplate.minimal)
                  Text('✦', style: TextStyle(fontSize: 18, color: _accent)),
                if (template == ShareTemplate.minimal)
                  Container(
                      width: 70,
                      height: 1,
                      color: _gold.withValues(alpha: 0.7)),
                SizedBox(height: story ? 28 : 18),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340),
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          style: _quran(size: quranSize, color: _textColor)
                              .copyWith(
                            shadows: template.bgAsset != null
                                ? const [
                                    Shadow(
                                        blurRadius: 14,
                                        color: Colors.black)
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: story ? 24 : 16),
                if (template == ShareTemplate.minimal)
                  Container(
                      width: 70,
                      height: 1,
                      color: _gold.withValues(alpha: 0.7))
                else
                  Container(
                      width: 60,
                      height: 1,
                      color: _gold.withValues(alpha: 0.45)),
                const SizedBox(height: 12),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(caption,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: _accent)),
                ),
                SizedBox(height: story ? 22 : 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🌙', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 6),
                    Text('تطبيق غـرباء',
                        style: GoogleFonts.amiri(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: _gold)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _background() {
    // القوالب ذات خلفية الصورة النظيفة.
    final asset = template.bgAsset;
    if (asset != null) {
      // المشاهد المشرقة تحتاج تعتيماً أكثر لقراءة النص.
      final bright = template == ShareTemplate.sunrise ||
          template == ShareTemplate.oasis;
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(asset, fit: BoxFit.cover),
          // تعتيم متدرج يضمن وضوح النص فوق أي مشهد.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: bright
                    ? [
                        Colors.black.withValues(alpha: 0.4),
                        Colors.black.withValues(alpha: 0.62),
                      ]
                    : [
                        Colors.black.withValues(alpha: 0.32),
                        Colors.black.withValues(alpha: 0.5),
                      ],
              ),
              border: _frameBorder,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ],
      );
    }
    switch (template) {
      case ShareTemplate.emerald:
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF13251D), Color(0xFF0A1410)],
            ),
            border: _frameBorder,
            borderRadius: BorderRadius.circular(24),
          ),
        );
      case ShareTemplate.parchment:
        return DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFF3ECD9),
            border: _frameBorder,
            borderRadius: BorderRadius.circular(24),
          ),
        );
      default: // minimal
        return DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF0D0D0D),
            border: _frameBorder,
            borderRadius: BorderRadius.circular(24),
          ),
        );
    }
  }
}

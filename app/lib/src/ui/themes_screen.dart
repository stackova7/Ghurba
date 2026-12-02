import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n.dart';
import '../prefs.dart';
import '../theme.dart';

/// شاشة ثيمات الألوان الاحترافية — معاينة حية تتحوّل بسلاسة عند الاختيار.
class ThemesScreen extends ConsumerStatefulWidget {
  const ThemesScreen({super.key});

  @override
  ConsumerState<ThemesScreen> createState() => _ThemesScreenState();
}

/// لوحة ألوان التمييز المخصصة — درجات دافئة وأنيقة يختار منها المستخدم.
const List<int> _accentPalette = [
  0xFFC9A227, // ذهبي كلاسيكي
  0xFFE0B84C, // ذهبي فاتح
  0xFFD8A46A, // ذهبي وردي
  0xFFCF7E4B, // نحاسي
  0xFFE08A3C, // كهرماني
  0xFF3F9A6E, // زمردي
  0xFF2FA4A0, // فيروزي
  0xFF3E7BD6, // أزرق ملكي
  0xFF8A5BD0, // بنفسجي
  0xFFCF5C7A, // وردي
  0xFFC7514A, // قرمزي
  0xFF9AA4AD, // فضي
];

class _ThemesScreenState extends ConsumerState<ThemesScreen>
    with SingleTickerProviderStateMixin {
  bool _justApplied = false;
  String _appliedName = '';
  int _applyTick = 0;

  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
      lowerBound: 1.0,
      upperBound: 1.07,
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  /// يعرض شارة التأكيد مع نبضة ناعمة متكررة أثناء ظهورها.
  void _flash(String name) {
    final tick = ++_applyTick;
    setState(() {
      _justApplied = true;
      _appliedName = name;
    });
    _pulse.repeat(reverse: true);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted || tick != _applyTick) return;
      _pulse.stop();
      _pulse.value = 1.0;
      setState(() => _justApplied = false);
    });
  }

  void _apply(GhurbaTheme t) {
    ref.read(themeIdProvider.notifier).set(t.id);
    _flash(t.name);
  }

  void _applyAccent(int? argb, String name) {
    ref.read(accentColorProvider.notifier).set(argb);
    _flash(name);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final currentId = ref.watch(themeIdProvider);
    final dark = ref.watch(darkModeProvider);
    final accent = ref.watch(accentColorProvider);
    final accentColor = accent == null ? null : Color(accent);

    return Scaffold(
      appBar: AppBar(title: Text(tr('ثيم الألوان', 'Color Theme'))),
      body: Column(
        children: [
          // ===== المعاينة الحية =====
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Icon(Icons.visibility_outlined, size: 18, color: c.gold),
                const SizedBox(width: 8),
                Text(tr('معاينة حية', 'Live preview'),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: c.text)),
                const Spacer(),
                // شارة "تم التطبيق" — تنزلق وتنبض بلطف عند الظهور
                ScaleTransition(
                  scale: _pulse,
                  alignment: Alignment.centerRight,
                  child: AnimatedSlide(
                    offset: _justApplied ? Offset.zero : const Offset(0, -0.4),
                    duration: const Duration(milliseconds: 250),
                    child: AnimatedOpacity(
                      opacity: _justApplied ? 1 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: c.green.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: c.green),
                          boxShadow: [
                            BoxShadow(
                              color: c.green.withValues(alpha: 0.28),
                              blurRadius: 10,
                              spreadRadius: 0.5,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, size: 15, color: c.green),
                            const SizedBox(width: 5),
                            Text(
                                '${tr('تم تطبيق', 'Applied')} $_appliedName',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    color: c.green,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // معاينتان جنباً لجنب: داكن + فاتح للثيم الحالي
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _MiniPreview(
                    palette:
                        currentTheme().dark.withAccent(accentColor, dark: true),
                    label: tr('داكن', 'Dark'),
                    icon: Icons.nightlight_round,
                    active: dark,
                    onTap: () =>
                        ref.read(darkModeProvider.notifier).set(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniPreview(
                    palette: currentTheme()
                        .light
                        .withAccent(accentColor, dark: false),
                    label: tr('فاتح', 'Light'),
                    icon: Icons.wb_sunny_outlined,
                    active: !dark,
                    onTap: () =>
                        ref.read(darkModeProvider.notifier).set(false),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // ===== قائمة الثيمات =====
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // --- لون التمييز المخصص ---
                _SectionLabel(
                  icon: Icons.palette_outlined,
                  text: tr('لون التمييز', 'Accent color'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    // زر الافتراضي — يعرض ذهبي الثيم الأصلي (قبل أي تخصيص)
                    _AccentDot(
                      color: (dark ? currentTheme().dark : currentTheme().light)
                          .gold,
                      selected: accent == null,
                      isDefault: true,
                      onTap: () => _applyAccent(
                          null, tr('اللون الافتراضي', 'Default')),
                    ),
                    for (final argb in _accentPalette)
                      _AccentDot(
                        color: Color(argb),
                        selected: accent == argb,
                        onTap: () => _applyAccent(
                            argb, tr('لون مخصص', 'Custom color')),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(height: 1),
                const SizedBox(height: 16),
                // --- الثيمات ---
                _SectionLabel(
                  icon: Icons.style_outlined,
                  text: tr('الثيمات', 'Themes'),
                ),
                const SizedBox(height: 12),
                for (final t in kThemes)
                  _ThemeTile(
                    theme: t,
                    dark: dark,
                    selected: t.id == currentId,
                    onTap: () => _apply(t),
                  ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                      tr('يعمل مع الوضع الداكن والفاتح',
                          'Works in dark & light mode'),
                      style: TextStyle(fontSize: 11, color: c.textDim)),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// عنوان قسم صغير بأيقونة.
class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String text;
  const _SectionLabel({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Row(
      children: [
        Icon(icon, size: 18, color: c.gold),
        const SizedBox(width: 8),
        Text(text,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: c.text)),
      ],
    );
  }
}

/// دائرة اختيار لون التمييز — تُبرز اللون المختار بحلقة وعلامة.
class _AccentDot extends StatelessWidget {
  final Color color;
  final bool selected;
  final bool isDefault;
  final VoidCallback onTap;

  const _AccentDot({
    required this.color,
    required this.selected,
    required this.onTap,
    this.isDefault = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    // لون العلامة داخل الدائرة يتباين مع سطوع اللون.
    final onColor =
        color.computeLuminance() > 0.6 ? Colors.black87 : Colors.white;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? c.text : c.cardBorder,
            width: selected ? 3 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.45),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: selected
            ? Icon(Icons.check, size: 24, color: onColor)
            : (isDefault
                ? Icon(Icons.auto_awesome, size: 20, color: onColor)
                : null),
      ),
    );
  }
}

/// معاينة مصغّرة لبطاقة التطبيق بلوحة ألوان محددة (داكنة أو فاتحة).
/// قابلة للنقر لتبديل الوضع، مع إطار يبرز الوضع النشط.
class _MiniPreview extends StatelessWidget {
  final GhurbaColors palette;
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _MiniPreview({
    required this.palette,
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final ring = context.gc.gold;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active ? ring : p.cardBorder,
            width: active ? 2.4 : 1,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: ring.withValues(alpha: 0.25),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // شارة الوضع
            Row(
              children: [
                Icon(icon, size: 13, color: p.gold),
                const SizedBox(width: 5),
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: p.gold)),
                const Spacer(),
                if (active)
                  Icon(Icons.check_circle, size: 14, color: p.gold),
              ],
            ),
            const SizedBox(height: 10),
            // بطاقة صلاة مصغّرة
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.wb_sunny_outlined,
                          size: 14, color: p.gold),
                      const SizedBox(width: 6),
                      Text('العصر',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: p.text)),
                      const Spacer(),
                      Text('١٦:٤٢',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: p.gold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: 0.64,
                      minHeight: 5,
                      backgroundColor: p.surface,
                      color: p.green,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // آية بخط أميري
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                'إِنَّ مَعَ الْعُسْرِ يُسْرًا',
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(
                    fontSize: 14, height: 1.5, color: p.text),
              ),
            ),
            const SizedBox(height: 8),
            // أزرار مصغّرة
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.gold,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('استماع',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: p.bg)),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.gold),
                  ),
                  child: Icon(Icons.favorite, size: 12, color: p.gold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// بطاقة ثيم في القائمة — تعرض هوية الثيم اللونية.
class _ThemeTile extends StatelessWidget {
  final GhurbaTheme theme;
  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.theme,
    required this.dark,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    // نعرض الثيم بنسخته المطابقة للوضع الحالي (داكن/فاتح).
    final p = dark ? theme.dark : theme.light;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? c.gold : c.cardBorder,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // معاينة مصغّرة لألوان الثيم
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: p.bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration:
                            BoxDecoration(shape: BoxShape.circle, color: p.gold),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 34,
                        height: 5,
                        decoration: BoxDecoration(
                            color: p.green,
                            borderRadius: BorderRadius.circular(3)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(theme.name,
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: c.text)),
                      const SizedBox(height: 6),
                      // شريط ألوان الثيم
                      Row(
                        children: [
                          for (final col in [
                            p.gold,
                            p.goldLight,
                            p.green,
                            p.card,
                            p.bg
                          ])
                            Container(
                              width: 22,
                              height: 12,
                              margin: const EdgeInsets.only(left: 4),
                              decoration: BoxDecoration(
                                color: col,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(color: c.cardBorder),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                // مؤشر الاختيار
                if (selected)
                  Icon(Icons.check_circle, color: c.gold, size: 26)
                else
                  Icon(Icons.radio_button_off,
                      color: c.textDim, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/fonts.dart';

/// ألوان هوية «غرباء» — زمردي داكن + ذهبي، مأخوذة من شاشات التصميم.
class GhurbaColors {
  final Color bg;
  final Color surface;
  final Color card;
  final Color cardBorder;
  final Color gold;
  final Color goldLight;
  final Color green;
  final Color text;
  final Color textDim;
  final Color danger;

  const GhurbaColors({
    required this.bg,
    required this.surface,
    required this.card,
    required this.cardBorder,
    required this.gold,
    required this.goldLight,
    required this.green,
    required this.text,
    required this.textDim,
    required this.danger,
  });

  GhurbaColors copyWith({
    Color? gold,
    Color? goldLight,
    Color? cardBorder,
  }) =>
      GhurbaColors(
        bg: bg,
        surface: surface,
        card: card,
        cardBorder: cardBorder ?? this.cardBorder,
        gold: gold ?? this.gold,
        goldLight: goldLight ?? this.goldLight,
        green: green,
        text: text,
        textDim: textDim,
        danger: danger,
      );

  /// يستبدل لون التمييز (الذهبي) بلون مخصص يختاره المستخدم،
  /// مع اشتقاق درجة فاتحة/غامقة متناسقة وحدود بطاقة مطابقة.
  GhurbaColors withAccent(Color? accent, {required bool dark}) {
    if (accent == null) return this;
    final hsl = HSLColor.fromColor(accent);
    final variant = dark
        ? hsl.withLightness((hsl.lightness + 0.15).clamp(0.0, 1.0))
        : hsl.withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0));
    return copyWith(
      gold: accent,
      goldLight: variant.toColor(),
      cardBorder: accent.withValues(alpha: dark ? 0.25 : 0.4),
    );
  }

  static const dark = GhurbaColors(
    bg: Color(0xFF0A1410),
    surface: Color(0xFF0F1F18),
    card: Color(0xFF13251D),
    cardBorder: Color(0x40C9A227),
    gold: Color(0xFFC9A227),
    goldLight: Color(0xFFE3C567),
    green: Color(0xFF6FA57C),
    text: Color(0xFFEDE7D6),
    textDim: Color(0xFF9DB5A5),
    danger: Color(0xFFC96A5A),
  );

  static const light = GhurbaColors(
    bg: Color(0xFFF3EFE4),
    surface: Color(0xFFEAE5D6),
    card: Color(0xFFFDFBF4),
    cardBorder: Color(0x66997A18),
    gold: Color(0xFF96771A),
    goldLight: Color(0xFF7C6210),
    green: Color(0xFF3F6E50),
    text: Color(0xFF20291F),
    textDim: Color(0xFF5A6B5C),
    danger: Color(0xFFA84434),
  );
}

/// ثيم كامل: نسخة داكنة وفاتحة.
class GhurbaTheme {
  final String id;
  final String name;
  final GhurbaColors dark;
  final GhurbaColors light;
  const GhurbaTheme(this.id, this.name, this.dark, this.light);

  /// لون الشارة المعروض في مختار الثيمات.
  Color get swatch => dark.gold;
  Color get swatchBg => dark.bg;
}

const List<GhurbaTheme> kThemes = [
  // 1) الزمردي الذهبي (الأصل)
  GhurbaTheme('emerald', 'الزمردي', GhurbaColors.dark, GhurbaColors.light),

  // 2) الملكي — أزرق ليلي + ذهبي
  GhurbaTheme(
    'royal',
    'الملكي',
    GhurbaColors(
      bg: Color(0xFF0A0F1E),
      surface: Color(0xFF101829),
      card: Color(0xFF15223B),
      cardBorder: Color(0x40C9A227),
      gold: Color(0xFFC9A227),
      goldLight: Color(0xFFE3C567),
      green: Color(0xFF6E93C4),
      text: Color(0xFFE7EAF3),
      textDim: Color(0xFF9AA6C2),
      danger: Color(0xFFC96A5A),
    ),
    GhurbaColors(
      bg: Color(0xFFEEF1F8),
      surface: Color(0xFFE1E6F1),
      card: Color(0xFFFBFCFE),
      cardBorder: Color(0x66335A9A),
      gold: Color(0xFF335A9A),
      goldLight: Color(0xFF264778),
      green: Color(0xFF3F6E50),
      text: Color(0xFF1A2338),
      textDim: Color(0xFF566078),
      danger: Color(0xFFA84434),
    ),
  ),

  // 3) البنفسجي — أرجواني عميق + ذهبي
  GhurbaTheme(
    'amethyst',
    'البنفسجي',
    GhurbaColors(
      bg: Color(0xFF150E22),
      surface: Color(0xFF1E1533),
      card: Color(0xFF261A40),
      cardBorder: Color(0x40C9A227),
      gold: Color(0xFFD3B15E),
      goldLight: Color(0xFFEBD08A),
      green: Color(0xFF9E7FC7),
      text: Color(0xFFEDE7F5),
      textDim: Color(0xFFAFA0C8),
      danger: Color(0xFFC96A8A),
    ),
    GhurbaColors(
      bg: Color(0xFFF3EFF8),
      surface: Color(0xFFE8E1F2),
      card: Color(0xFFFDFBFF),
      cardBorder: Color(0x666A4A9A),
      gold: Color(0xFF6A4A9A),
      goldLight: Color(0xFF503576),
      green: Color(0xFF6A4A9A),
      text: Color(0xFF241A34),
      textDim: Color(0xFF645872),
      danger: Color(0xFFA8446A),
    ),
  ),

  // 4) الفحمي — رمادي أنيق + ذهبي
  GhurbaTheme(
    'onyx',
    'الفحمي',
    GhurbaColors(
      bg: Color(0xFF0E0F11),
      surface: Color(0xFF17191C),
      card: Color(0xFF1F2226),
      cardBorder: Color(0x40C9A227),
      gold: Color(0xFFCBA83E),
      goldLight: Color(0xFFE6CA76),
      green: Color(0xFF8A9AA0),
      text: Color(0xFFECEDEF),
      textDim: Color(0xFF9BA1A8),
      danger: Color(0xFFC96A5A),
    ),
    GhurbaColors(
      bg: Color(0xFFF2F3F5),
      surface: Color(0xFFE6E8EB),
      card: Color(0xFFFCFCFD),
      cardBorder: Color(0x66807030),
      gold: Color(0xFF7A6A28),
      goldLight: Color(0xFF5F5320),
      green: Color(0xFF4C6068),
      text: Color(0xFF1B1D20),
      textDim: Color(0xFF5A606A),
      danger: Color(0xFFA84434),
    ),
  ),

  // 5) العنابي — نبيذي دافئ + ذهبي وردي
  GhurbaTheme(
    'maroon',
    'العنابي',
    GhurbaColors(
      bg: Color(0xFF1A0D10),
      surface: Color(0xFF261317),
      card: Color(0xFF321A1F),
      cardBorder: Color(0x40D8A46A),
      gold: Color(0xFFD8A46A),
      goldLight: Color(0xFFEFC58F),
      green: Color(0xFFC98B7A),
      text: Color(0xFFF3E7E2),
      textDim: Color(0xFFC4A69E),
      danger: Color(0xFFD9695A),
    ),
    GhurbaColors(
      bg: Color(0xFFF8EFEC),
      surface: Color(0xFFEEDFDA),
      card: Color(0xFFFFFBF9),
      cardBorder: Color(0x668A4A38),
      gold: Color(0xFF9A5238),
      goldLight: Color(0xFF763D2A),
      green: Color(0xFF8A5240),
      text: Color(0xFF2E1A16),
      textDim: Color(0xFF6E5850),
      danger: Color(0xFFA84434),
    ),
  ),

  // 6) الفيروزي — تركوازي عميق + نحاسي
  GhurbaTheme(
    'teal',
    'الفيروزي',
    GhurbaColors(
      bg: Color(0xFF071614),
      surface: Color(0xFF0C201D),
      card: Color(0xFF102B27),
      cardBorder: Color(0x40C98A4A),
      gold: Color(0xFFD79A5A),
      goldLight: Color(0xFFEEBC85),
      green: Color(0xFF5AB0A5),
      text: Color(0xFFE3F0EC),
      textDim: Color(0xFF93B5AE),
      danger: Color(0xFFC96A5A),
    ),
    GhurbaColors(
      bg: Color(0xFFEBF3F0),
      surface: Color(0xFFDDE9E5),
      card: Color(0xFFFAFDFC),
      cardBorder: Color(0x66206A5E),
      gold: Color(0xFFA05C2A),
      goldLight: Color(0xFF7E4720),
      green: Color(0xFF206A5E),
      text: Color(0xFF12211E),
      textDim: Color(0xFF52655F),
      danger: Color(0xFFA84434),
    ),
  ),
];

/// الثيم المختار حالياً — يُحدَّث من المزوّد في main().
class AppTheme {
  static String id = 'emerald';

  /// لون تمييز مخصص (ARGB) يتجاوز ذهبي الثيم — null يعني لون الثيم الأصلي.
  static int? accent;

  static Color? get accentColor => accent == null ? null : Color(accent!);
}

GhurbaTheme currentTheme() =>
    kThemes.firstWhere((t) => t.id == AppTheme.id, orElse: () => kThemes.first);

extension GhurbaColorsX on BuildContext {
  GhurbaColors get gc {
    final t = currentTheme();
    final dark = Theme.of(this).brightness == Brightness.dark;
    final base = dark ? t.dark : t.light;
    return base.withAccent(AppTheme.accentColor, dark: dark);
  }
}

/// الخطوط المختارة حالياً — تُحدَّث من مزودي الخطوط عند بناء التطبيق.
class AppFonts {
  static String quran = 'Amiri';
  static String ui = 'IBM Plex Sans Arabic';
}

/// خط النصوص القرآنية والأذكار — يتبع اختيار المستخدم.
TextStyle quranStyle(BuildContext context,
    {double size = 24, double height = 2.0, Color? color}) {
  final resolved = color ?? context.gc.text;
  final builder = kFontStyles[AppFonts.quran];
  if (builder != null) {
    return builder(fontSize: size, height: height, color: resolved);
  }
  return GoogleFonts.amiri(fontSize: size, height: height, color: resolved);
}

ThemeData buildTheme(
    {required bool dark, String? uiFont, String? themeId, int? accent}) {
  final theme = kThemes.firstWhere((t) => t.id == (themeId ?? AppTheme.id),
      orElse: () => kThemes.first);
  final accentColor = accent == null ? null : Color(accent);
  final c = (dark ? theme.dark : theme.light).withAccent(accentColor, dark: dark);
  final brightness = dark ? Brightness.dark : Brightness.light;
  final base = ThemeData(brightness: brightness, useMaterial3: true);
  final themeBuilder = kUiTextThemes[uiFont ?? AppFonts.ui] ??
      GoogleFonts.ibmPlexSansArabicTextTheme;
  final textTheme = themeBuilder(base.textTheme)
      .apply(bodyColor: c.text, displayColor: c.text);

  return base.copyWith(
    scaffoldBackgroundColor: c.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: c.gold,
      secondary: c.green,
      surface: c.surface,
      error: c.danger,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      elevation: 0,
      centerTitle: true,
      foregroundColor: c.gold,
      titleTextStyle: GoogleFonts.amiri(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: c.gold,
      ),
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.cardBorder),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.cardBorder, thickness: 1),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(c.text),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.green : c.surface,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: c.surface,
      selectedItemColor: c.gold,
      unselectedItemColor: c.textDim,
      type: BottomNavigationBarType.fixed,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.card,
      contentTextStyle: textTheme.bodyMedium,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

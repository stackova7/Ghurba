import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// سجل الخطوط العربية المتاحة — إشارات صريحة لكل خط حتى يحذف المترجم
/// بقية خطوط Google Fonts من الحزمة (استخدام getFont يضخّم التطبيق ~30MB).
class ArabicFont {
  final String family;
  final String label;

  const ArabicFont(this.family, this.label);
}

/// خطوط تليق بنص القرآن والأذكار (نسخية وتراثية).
const List<ArabicFont> kQuranFonts = [
  ArabicFont('Amiri', 'أميري'),
  ArabicFont('Amiri Quran', 'أميري قرآن'),
  ArabicFont('Scheherazade New', 'شهرزاد'),
  ArabicFont('Lateef', 'لطيف'),
  ArabicFont('Noto Naskh Arabic', 'نسخ'),
  ArabicFont('Markazi Text', 'مركزي'),
  ArabicFont('Harmattan', 'هارمتان'),
  ArabicFont('Gulzar', 'كلزار'),
  ArabicFont('Aref Ruqaa', 'رقعة'),
  ArabicFont('Katibeh', 'كاتبة'),
];

/// خطوط واجهة عصرية.
const List<ArabicFont> kUiFonts = [
  ArabicFont('IBM Plex Sans Arabic', 'IBM بلكس'),
  ArabicFont('Cairo', 'القاهرة'),
  ArabicFont('Tajawal', 'تجوال'),
  ArabicFont('Almarai', 'المراعي'),
  ArabicFont('Readex Pro', 'ريدكس'),
  ArabicFont('Noto Kufi Arabic', 'كوفي'),
  ArabicFont('Changa', 'تشانغا'),
  ArabicFont('El Messiri', 'المسيري'),
  ArabicFont('Mada', 'مدى'),
  ArabicFont('Alexandria', 'الإسكندرية'),
  ArabicFont('Zain', 'زين'),
  ArabicFont('Baloo Bhaijaan 2', 'بالو'),
];

typedef _StyleBuilder = TextStyle Function(
    {double? fontSize, double? height, Color? color});

/// بناة الأنماط — لكل الخطوط (للمعاينة ولنص القرآن).
final Map<String, _StyleBuilder> kFontStyles = {
  'Amiri': ({fontSize, height, color}) =>
      GoogleFonts.amiri(fontSize: fontSize, height: height, color: color),
  'Amiri Quran': ({fontSize, height, color}) => GoogleFonts.amiriQuran(
      fontSize: fontSize, height: height, color: color),
  'Scheherazade New': ({fontSize, height, color}) =>
      GoogleFonts.scheherazadeNew(
          fontSize: fontSize, height: height, color: color),
  'Lateef': ({fontSize, height, color}) =>
      GoogleFonts.lateef(fontSize: fontSize, height: height, color: color),
  'Noto Naskh Arabic': ({fontSize, height, color}) =>
      GoogleFonts.notoNaskhArabic(
          fontSize: fontSize, height: height, color: color),
  'Markazi Text': ({fontSize, height, color}) => GoogleFonts.markaziText(
      fontSize: fontSize, height: height, color: color),
  'Harmattan': ({fontSize, height, color}) => GoogleFonts.harmattan(
      fontSize: fontSize, height: height, color: color),
  'Gulzar': ({fontSize, height, color}) =>
      GoogleFonts.gulzar(fontSize: fontSize, height: height, color: color),
  'Aref Ruqaa': ({fontSize, height, color}) => GoogleFonts.arefRuqaa(
      fontSize: fontSize, height: height, color: color),
  'Katibeh': ({fontSize, height, color}) =>
      GoogleFonts.katibeh(fontSize: fontSize, height: height, color: color),
  'IBM Plex Sans Arabic': ({fontSize, height, color}) =>
      GoogleFonts.ibmPlexSansArabic(
          fontSize: fontSize, height: height, color: color),
  'Cairo': ({fontSize, height, color}) =>
      GoogleFonts.cairo(fontSize: fontSize, height: height, color: color),
  'Tajawal': ({fontSize, height, color}) =>
      GoogleFonts.tajawal(fontSize: fontSize, height: height, color: color),
  'Almarai': ({fontSize, height, color}) =>
      GoogleFonts.almarai(fontSize: fontSize, height: height, color: color),
  'Readex Pro': ({fontSize, height, color}) => GoogleFonts.readexPro(
      fontSize: fontSize, height: height, color: color),
  'Noto Kufi Arabic': ({fontSize, height, color}) =>
      GoogleFonts.notoKufiArabic(
          fontSize: fontSize, height: height, color: color),
  'Changa': ({fontSize, height, color}) =>
      GoogleFonts.changa(fontSize: fontSize, height: height, color: color),
  'El Messiri': ({fontSize, height, color}) => GoogleFonts.elMessiri(
      fontSize: fontSize, height: height, color: color),
  'Mada': ({fontSize, height, color}) =>
      GoogleFonts.mada(fontSize: fontSize, height: height, color: color),
  'Alexandria': ({fontSize, height, color}) => GoogleFonts.alexandria(
      fontSize: fontSize, height: height, color: color),
  'Zain': ({fontSize, height, color}) =>
      GoogleFonts.zain(fontSize: fontSize, height: height, color: color),
  'Baloo Bhaijaan 2': ({fontSize, height, color}) =>
      GoogleFonts.balooBhaijaan2(
          fontSize: fontSize, height: height, color: color),
};

/// بناة سمات النص لخطوط الواجهة.
final Map<String, TextTheme Function(TextTheme)> kUiTextThemes = {
  'IBM Plex Sans Arabic': GoogleFonts.ibmPlexSansArabicTextTheme,
  'Cairo': GoogleFonts.cairoTextTheme,
  'Tajawal': GoogleFonts.tajawalTextTheme,
  'Almarai': GoogleFonts.almaraiTextTheme,
  'Readex Pro': GoogleFonts.readexProTextTheme,
  'Noto Kufi Arabic': GoogleFonts.notoKufiArabicTextTheme,
  'Changa': GoogleFonts.changaTextTheme,
  'El Messiri': GoogleFonts.elMessiriTextTheme,
  'Mada': GoogleFonts.madaTextTheme,
  'Alexandria': GoogleFonts.alexandriaTextTheme,
  'Zain': GoogleFonts.zainTextTheme,
  'Baloo Bhaijaan 2': GoogleFonts.balooBhaijaan2TextTheme,
};

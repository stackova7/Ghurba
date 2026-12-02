/// بيانات السور الـ114 — الاسم، عدد الآيات، مكية/مدنية (وفق مصحف المدينة).
class Surah {
  final int number;
  final String name;
  final int ayahs;
  final bool makki;

  const Surah(this.number, this.name, this.ayahs, this.makki);

  String get type => makki ? 'مكية' : 'مدنية';
}

const List<Surah> kSurahs = [
  Surah(1, 'الفاتحة', 7, true),
  Surah(2, 'البقرة', 286, false),
  Surah(3, 'آل عمران', 200, false),
  Surah(4, 'النساء', 176, false),
  Surah(5, 'المائدة', 120, false),
  Surah(6, 'الأنعام', 165, true),
  Surah(7, 'الأعراف', 206, true),
  Surah(8, 'الأنفال', 75, false),
  Surah(9, 'التوبة', 129, false),
  Surah(10, 'يونس', 109, true),
  Surah(11, 'هود', 123, true),
  Surah(12, 'يوسف', 111, true),
  Surah(13, 'الرعد', 43, false),
  Surah(14, 'إبراهيم', 52, true),
  Surah(15, 'الحجر', 99, true),
  Surah(16, 'النحل', 128, true),
  Surah(17, 'الإسراء', 111, true),
  Surah(18, 'الكهف', 110, true),
  Surah(19, 'مريم', 98, true),
  Surah(20, 'طه', 135, true),
  Surah(21, 'الأنبياء', 112, true),
  Surah(22, 'الحج', 78, false),
  Surah(23, 'المؤمنون', 118, true),
  Surah(24, 'النور', 64, false),
  Surah(25, 'الفرقان', 77, true),
  Surah(26, 'الشعراء', 227, true),
  Surah(27, 'النمل', 93, true),
  Surah(28, 'القصص', 88, true),
  Surah(29, 'العنكبوت', 69, true),
  Surah(30, 'الروم', 60, true),
  Surah(31, 'لقمان', 34, true),
  Surah(32, 'السجدة', 30, true),
  Surah(33, 'الأحزاب', 73, false),
  Surah(34, 'سبأ', 54, true),
  Surah(35, 'فاطر', 45, true),
  Surah(36, 'يس', 83, true),
  Surah(37, 'الصافات', 182, true),
  Surah(38, 'ص', 88, true),
  Surah(39, 'الزمر', 75, true),
  Surah(40, 'غافر', 85, true),
  Surah(41, 'فصلت', 54, true),
  Surah(42, 'الشورى', 53, true),
  Surah(43, 'الزخرف', 89, true),
  Surah(44, 'الدخان', 59, true),
  Surah(45, 'الجاثية', 37, true),
  Surah(46, 'الأحقاف', 35, true),
  Surah(47, 'محمد', 38, false),
  Surah(48, 'الفتح', 29, false),
  Surah(49, 'الحجرات', 18, false),
  Surah(50, 'ق', 45, true),
  Surah(51, 'الذاريات', 60, true),
  Surah(52, 'الطور', 49, true),
  Surah(53, 'النجم', 62, true),
  Surah(54, 'القمر', 55, true),
  Surah(55, 'الرحمن', 78, false),
  Surah(56, 'الواقعة', 96, true),
  Surah(57, 'الحديد', 29, false),
  Surah(58, 'المجادلة', 22, false),
  Surah(59, 'الحشر', 24, false),
  Surah(60, 'الممتحنة', 13, false),
  Surah(61, 'الصف', 14, false),
  Surah(62, 'الجمعة', 11, false),
  Surah(63, 'المنافقون', 11, false),
  Surah(64, 'التغابن', 18, false),
  Surah(65, 'الطلاق', 12, false),
  Surah(66, 'التحريم', 12, false),
  Surah(67, 'الملك', 30, true),
  Surah(68, 'القلم', 52, true),
  Surah(69, 'الحاقة', 52, true),
  Surah(70, 'المعارج', 44, true),
  Surah(71, 'نوح', 28, true),
  Surah(72, 'الجن', 28, true),
  Surah(73, 'المزمل', 20, true),
  Surah(74, 'المدثر', 56, true),
  Surah(75, 'القيامة', 40, true),
  Surah(76, 'الإنسان', 31, false),
  Surah(77, 'المرسلات', 50, true),
  Surah(78, 'النبأ', 40, true),
  Surah(79, 'النازعات', 46, true),
  Surah(80, 'عبس', 42, true),
  Surah(81, 'التكوير', 29, true),
  Surah(82, 'الانفطار', 19, true),
  Surah(83, 'المطففين', 36, true),
  Surah(84, 'الانشقاق', 25, true),
  Surah(85, 'البروج', 22, true),
  Surah(86, 'الطارق', 17, true),
  Surah(87, 'الأعلى', 19, true),
  Surah(88, 'الغاشية', 26, true),
  Surah(89, 'الفجر', 30, true),
  Surah(90, 'البلد', 20, true),
  Surah(91, 'الشمس', 15, true),
  Surah(92, 'الليل', 21, true),
  Surah(93, 'الضحى', 11, true),
  Surah(94, 'الشرح', 8, true),
  Surah(95, 'التين', 8, true),
  Surah(96, 'العلق', 19, true),
  Surah(97, 'القدر', 5, true),
  Surah(98, 'البينة', 8, false),
  Surah(99, 'الزلزلة', 8, false),
  Surah(100, 'العاديات', 11, true),
  Surah(101, 'القارعة', 11, true),
  Surah(102, 'التكاثر', 8, true),
  Surah(103, 'العصر', 3, true),
  Surah(104, 'الهمزة', 9, true),
  Surah(105, 'الفيل', 5, true),
  Surah(106, 'قريش', 4, true),
  Surah(107, 'الماعون', 7, true),
  Surah(108, 'الكوثر', 3, true),
  Surah(109, 'الكافرون', 6, true),
  Surah(110, 'النصر', 3, false),
  Surah(111, 'المسد', 5, true),
  Surah(112, 'الإخلاص', 4, true),
  Surah(113, 'الفلق', 5, true),
  Surah(114, 'الناس', 6, true),
];

/// إجمالي آيات القرآن.
const int kTotalAyahs = 6236;

/// بداية كل جزء (السورة، الآية).
class JuzStart {
  final int juz;
  final int surah;
  final int ayah;
  const JuzStart(this.juz, this.surah, this.ayah);
}

const List<JuzStart> kJuzStarts = [
  JuzStart(1, 1, 1),
  JuzStart(2, 2, 142),
  JuzStart(3, 2, 253),
  JuzStart(4, 3, 93),
  JuzStart(5, 4, 24),
  JuzStart(6, 4, 148),
  JuzStart(7, 5, 82),
  JuzStart(8, 6, 111),
  JuzStart(9, 7, 88),
  JuzStart(10, 8, 41),
  JuzStart(11, 9, 93),
  JuzStart(12, 11, 6),
  JuzStart(13, 12, 53),
  JuzStart(14, 15, 1),
  JuzStart(15, 17, 1),
  JuzStart(16, 18, 75),
  JuzStart(17, 21, 1),
  JuzStart(18, 23, 1),
  JuzStart(19, 25, 21),
  JuzStart(20, 27, 56),
  JuzStart(21, 29, 46),
  JuzStart(22, 33, 31),
  JuzStart(23, 36, 28),
  JuzStart(24, 39, 32),
  JuzStart(25, 41, 47),
  JuzStart(26, 46, 1),
  JuzStart(27, 51, 31),
  JuzStart(28, 58, 1),
  JuzStart(29, 67, 1),
  JuzStart(30, 78, 1),
];

/// عدد صفحات مصحف المدينة.
const int kMushafPages = 604;

/// صفحة بداية كل سورة في مصحف المدينة (الفهرس = رقم السورة - 1).
const List<int> kSurahStartPages = [
  1, 2, 50, 77, 106, 128, 151, 177, 187, 208, //
  221, 235, 249, 255, 262, 267, 282, 293, 305, 312,
  322, 332, 342, 350, 359, 367, 377, 385, 396, 404,
  411, 415, 418, 428, 434, 440, 446, 453, 458, 467,
  477, 483, 489, 496, 499, 502, 507, 511, 515, 518,
  520, 523, 526, 528, 531, 534, 537, 542, 545, 549,
  551, 553, 554, 556, 558, 560, 562, 564, 566, 568,
  570, 572, 574, 575, 577, 578, 580, 582, 583, 585,
  586, 587, 587, 589, 590, 591, 591, 592, 593, 594,
  595, 595, 596, 596, 597, 597, 598, 598, 599, 599,
  600, 600, 601, 601, 601, 602, 602, 602, 603, 603,
  603, 604, 604, 604,
];

/// صفحة بداية كل جزء.
const List<int> kJuzStartPages = [
  1, 22, 42, 62, 82, 102, 121, 142, 162, 182, //
  201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
  402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
];

/// السورة التي تبدأ عندها الصفحة أو قبلها.
Surah surahOfPage(int page) {
  var result = kSurahs.first;
  for (var i = 0; i < kSurahStartPages.length; i++) {
    if (kSurahStartPages[i] <= page) result = kSurahs[i];
  }
  return result;
}

/// تقدير صفحة المصحف لآية معيّنة (لربط القارئ النصي بورد الختمة).
int pageOfAyah(int surah, int ayah) {
  final start = kSurahStartPages[surah - 1];
  final end = surah < 114 ? kSurahStartPages[surah] : kMushafPages + 1;
  final total = kSurahs[surah - 1].ayahs;
  final page = start + (((ayah - 1) / total) * (end - start)).floor();
  return page.clamp(1, kMushafPages);
}

/// رقم الجزء للصفحة.
int juzOfPage(int page) {
  var juz = 1;
  for (var i = 0; i < kJuzStartPages.length; i++) {
    if (kJuzStartPages[i] <= page) juz = i + 1;
  }
  return juz;
}

/// إزالة التشكيل من نص عربي (لسطر الدعاء المبسّط كما في التصميم).
String stripTashkeel(String text) {
  return text.replaceAll(RegExp('[ً-ْٰـ]'), '');
}

/// تحويل الأرقام إلى أرقام عربية مشرقية.
String arabicDigits(Object n) {
  const west = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const east = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  var s = n.toString();
  for (var i = 0; i < 10; i++) {
    s = s.replaceAll(west[i], east[i]);
  }
  return s;
}

/// نسبة التقدم في القراءة حتى (سورة، آية).
double readingProgress(int surah, int ayah) {
  if (surah < 1) return 0;
  var done = 0;
  for (final s in kSurahs) {
    if (s.number < surah) done += s.ayahs;
  }
  done += ayah;
  return (done / kTotalAyahs).clamp(0.0, 1.0);
}

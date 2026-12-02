import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../data/surahs.dart';

/// نص المصحف — رواية حفص بالرسم العثماني من AlQuran Cloud،
/// مع تخزين محلي دائم بعد أول تحميل (يعمل بعدها دون اتصال).
class AyahText {
  final int numberInSurah;
  final String text;
  const AyahText(this.numberInSurah, this.text);
}

class SurahText {
  final int number;
  final String name;
  final List<AyahText> ayahs;
  const SurahText(this.number, this.name, this.ayahs);
}

class QuranApi {
  static final Map<String, SurahText> _memory = {};

  static Future<File?> _cacheFile(int surah, String prefix) async {
    if (kIsWeb) return null;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/quran');
      if (!await folder.exists()) await folder.create(recursive: true);
      return File('${folder.path}/${prefix}_$surah.json');
    } catch (_) {
      return null;
    }
  }

  static SurahText _parse(Map<String, dynamic> data) {
    final ayahs = (data['ayahs'] as List)
        .map((a) => AyahText(a['numberInSurah'] as int, a['text'] as String))
        .toList();
    return SurahText(data['number'] as int, data['name'] as String, ayahs);
  }

  static Future<SurahText> _fetchEdition(
      int surah, String edition, String cachePrefix) async {
    final key = '$cachePrefix:$surah';
    final cached = _memory[key];
    if (cached != null) return cached;

    final file = await _cacheFile(surah, cachePrefix);
    if (file != null && await file.exists()) {
      try {
        final data =
            jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        final result = _parse(data);
        _memory[key] = result;
        return result;
      } catch (_) {
        // ملف تالف — نعيد التحميل من الشبكة.
      }
    }

    final res = await http
        .get(Uri.parse('https://api.alquran.cloud/v1/surah/$surah/$edition'))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('تعذر التحميل (${res.statusCode})');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    final result = _parse(data);
    _memory[key] = result;
    if (file != null) {
      try {
        await file.writeAsString(jsonEncode(data));
      } catch (_) {}
    }
    return result;
  }

  // القرآن كاملاً والتفسير الميسر مضمّنان كأصول — يعملان دون اتصال
  // من أول تشغيل. الشبكة احتياط فقط إن تعذر قراءة الأصول.
  static List<dynamic>? _quranBundle;
  static List<dynamic>? _tafsirBundle;

  static Future<List<dynamic>?> _loadAsset(String path) async {
    try {
      final raw = await rootBundle.loadString(path);
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final surahs = data['surahs'] as List;
      return surahs.length == 114 ? surahs : null;
    } catch (_) {
      return null;
    }
  }

  static Future<SurahText> _fromBundleOrNetwork({
    required int surah,
    required String asset,
    required String edition,
    required String cachePrefix,
    required List<dynamic>? bundle,
    required void Function(List<dynamic>?) saveBundle,
  }) async {
    final key = '$cachePrefix:$surah';
    final cached = _memory[key];
    if (cached != null) return cached;

    var list = bundle;
    if (list == null) {
      list = await _loadAsset(asset);
      saveBundle(list);
    }
    if (list != null) {
      final result = _parse(list[surah - 1] as Map<String, dynamic>);
      _memory[key] = result;
      return result;
    }
    return _fetchEdition(surah, edition, cachePrefix);
  }

  /// نص المصحف — حفص بالرسم العثماني.
  static Future<SurahText> fetchSurah(int surah) => _fromBundleOrNetwork(
        surah: surah,
        asset: 'assets/quran/uthmani.json',
        edition: 'quran-uthmani',
        cachePrefix: 'uthmani',
        bundle: _quranBundle,
        saveBundle: (b) => _quranBundle = b,
      );

  /// التفسير الميسر — إصدار مجمع الملك فهد.
  static Future<SurahText> fetchTafsir(int surah) => _fromBundleOrNetwork(
        surah: surah,
        asset: 'assets/quran/muyassar.json',
        edition: 'ar.muyassar',
        cachePrefix: 'muyassar',
        bundle: _tafsirBundle,
        saveBundle: (b) => _tafsirBundle = b,
      );

  // ---------- البحث في نص الآيات ----------

  static List<AyahHit>? _searchIndex;

  static Future<void> _buildIndex() async {
    if (_searchIndex != null) return;
    _quranBundle ??= await _loadAsset('assets/quran/uthmani.json');
    final bundle = _quranBundle;
    if (bundle == null) {
      _searchIndex = const [];
      return;
    }
    final index = <AyahHit>[];
    for (final s in bundle) {
      final surahNum = s['number'] as int;
      for (final a in s['ayahs'] as List) {
        final text = a['text'] as String;
        index.add(AyahHit(
          surah: surahNum,
          ayah: a['numberInSurah'] as int,
          text: text,
          normalized: normalizeArabic(text),
        ));
      }
    }
    _searchIndex = index;
  }

  /// البحث بكلمات من الآية — يتجاهل التشكيل واختلاف صور الألف.
  static Future<List<AyahHit>> searchAyahs(String query,
      {int limit = 20}) async {
    final q = normalizeArabic(query.trim());
    if (q.length < 3) return const [];
    await _buildIndex();
    final hits = <AyahHit>[];
    for (final hit in _searchIndex!) {
      if (hit.normalized.contains(q)) {
        hits.add(hit);
        if (hits.length >= limit) break;
      }
    }
    return hits;
  }
}

/// آية ضمن صفحة مصحف (لوضع النص الحاد).
class PageAyah {
  final int surah;
  final String surahName;
  final int ayah;
  final String text;

  const PageAyah({
    required this.surah,
    required this.surahName,
    required this.ayah,
    required this.text,
  });
}

/// نص صفحات مصحف المدينة (604) — مضمّنة كأصل، تعمل دون إنترنت من أول تشغيل.
final Map<int, List<PageAyah>> _pageMemory = {};
List<List<PageAyah>>? _pagesBundle;

Future<void> _loadPagesBundle() async {
  if (_pagesBundle != null) return;
  try {
    final raw = await rootBundle.loadString('assets/quran/pages.json');
    final list = jsonDecode(raw) as List;
    _pagesBundle = [
      for (final page in list)
        [
          for (final a in page as List)
            PageAyah(
              surah: a['s'] as int,
              surahName: a['n'] as String,
              ayah: a['a'] as int,
              text: a['t'] as String,
            ),
        ],
    ];
  } catch (_) {
    _pagesBundle = const []; // علامة "حاولنا وفشلنا" — نلجأ للشبكة.
  }
}

Future<List<PageAyah>> fetchMushafPageText(int page) async {
  final cached = _pageMemory[page];
  if (cached != null) return cached;

  // 1) الأصل المضمّن — المصدر الأساسي، فوري ودون اتصال.
  await _loadPagesBundle();
  final bundle = _pagesBundle;
  if (bundle != null && page >= 1 && page <= bundle.length) {
    final result = bundle[page - 1];
    if (result.isNotEmpty) {
      _pageMemory[page] = result;
      return result;
    }
  }

  // 2) احتياط (لو تعذّر الأصل): التخزين المحلي ثم الشبكة.
  Future<File?> cacheFile() async {
    if (kIsWeb) return null;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/mushaf_text');
      if (!await folder.exists()) await folder.create(recursive: true);
      return File('${folder.path}/page_$page.json');
    } catch (_) {
      return null;
    }
  }

  List<PageAyah> parse(List raw) => [
        for (final a in raw)
          PageAyah(
            surah: a['s'] as int,
            surahName: a['n'] as String,
            ayah: a['a'] as int,
            text: a['t'] as String,
          ),
      ];

  final file = await cacheFile();
  if (file != null && await file.exists()) {
    try {
      final result = parse(jsonDecode(await file.readAsString()) as List);
      _pageMemory[page] = result;
      return result;
    } catch (_) {}
  }

  final res = await http
      .get(Uri.parse('https://api.alquran.cloud/v1/page/$page/quran-uthmani'))
      .timeout(const Duration(seconds: 20));
  if (res.statusCode != 200) {
    throw Exception('تعذر تحميل الصفحة');
  }
  final data = (jsonDecode(utf8.decode(res.bodyBytes))
      as Map<String, dynamic>)['data'] as Map<String, dynamic>;
  final compact = [
    for (final a in data['ayahs'] as List)
      {
        's': a['surah']['number'],
        'n': a['surah']['name'],
        'a': a['numberInSurah'],
        't': a['text'],
      },
  ];
  final result = parse(compact);
  _pageMemory[page] = result;
  if (file != null) {
    try {
      await file.writeAsString(jsonEncode(compact));
    } catch (_) {}
  }
  return result;
}

class AyahHit {
  final int surah;
  final int ayah;
  final String text;
  final String normalized;

  const AyahHit({
    required this.surah,
    required this.ayah,
    required this.text,
    required this.normalized,
  });
}

/// تطبيع للبحث: إزالة التشكيل وتوحيد الألف والياء.
String normalizeArabic(String s) {
  return stripTashkeel(s)
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي');
}

final surahTextProvider =
    FutureProvider.family<SurahText, int>((ref, surah) async {
  return QuranApi.fetchSurah(surah);
});

final tafsirProvider =
    FutureProvider.family<SurahText, int>((ref, surah) async {
  return QuranApi.fetchTafsir(surah);
});

/// إزالة البسملة من نص الآية الأولى (تُعرض مستقلة أعلى السورة).
String stripBasmala(String text, int surah, int numberInSurah) {
  if (surah == 1 || surah == 9 || numberInSurah != 1) return text;
  // البسملة تنتهي بكلمة «الرحيم» — نبحث عنها في أول 60 حرفاً.
  final search = text.length < 60 ? text : text.substring(0, 60);
  final idx = search.indexOf('حِيمِ');
  if (idx == -1) return text;
  return text.substring(idx + 'حِيمِ'.length).trim();
}

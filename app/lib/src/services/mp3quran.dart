import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// تكامل mp3quran.net API v3 — مكتبة القراء الصوتية.
class Moshaf {
  final int id;
  final String name;
  final String server;
  final int surahTotal;
  final Set<int> surahs;

  const Moshaf({
    required this.id,
    required this.name,
    required this.server,
    required this.surahTotal,
    required this.surahs,
  });

  String audioUrl(int surah) =>
      '$server${surah.toString().padLeft(3, '0')}.mp3';
}

class Reciter {
  final int id;
  final String name;
  final String letter;
  final List<Moshaf> moshafs;

  const Reciter({
    required this.id,
    required this.name,
    required this.letter,
    required this.moshafs,
  });

  /// المصحف الافتراضي: نفضّل حفص المرتل، ثم الأول.
  Moshaf? get defaultMoshaf {
    if (moshafs.isEmpty) return null;
    for (final m in moshafs) {
      if (m.name.contains('حفص') && !m.name.contains('معلم')) return m;
    }
    return moshafs.first;
  }
}

class Mp3QuranApi {
  static List<Reciter>? _cache;

  static Future<List<Reciter>> fetchReciters() async {
    final cached = _cache;
    if (cached != null) return cached;
    final res = await http
        .get(Uri.parse('https://www.mp3quran.net/api/v3/reciters?language=ar'))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('تعذر تحميل قائمة القراء (${res.statusCode})');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final list = (body['reciters'] as List).map((r) {
      final moshafs = ((r['moshaf'] as List?) ?? []).map((m) {
        final surahList = (m['surah_list'] as String? ?? '');
        final surahs = surahList
            .split(',')
            .map((s) => int.tryParse(s.trim()))
            .whereType<int>()
            .toSet();
        return Moshaf(
          id: m['id'] as int,
          name: m['name'] as String? ?? '',
          server: m['server'] as String? ?? '',
          surahTotal: m['surah_total'] as int? ?? surahs.length,
          surahs: surahs,
        );
      }).toList();
      return Reciter(
        id: r['id'] as int,
        name: (r['name'] as String? ?? '').trim(),
        letter: r['letter'] as String? ?? '',
        moshafs: moshafs,
      );
    }).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    _cache = list;
    return list;
  }
}

final recitersProvider = FutureProvider<List<Reciter>>((ref) async {
  return Mp3QuranApi.fetchReciters();
});

/// إذاعات القرآن المباشرة.
class RadioStation {
  final int id;
  final String name;
  final String url;

  const RadioStation({
    required this.id,
    required this.name,
    required this.url,
  });
}

Future<List<RadioStation>> _fetchRadios() async {
  final res = await http
      .get(Uri.parse('https://www.mp3quran.net/api/v3/radios?language=ar'))
      .timeout(const Duration(seconds: 20));
  if (res.statusCode != 200) {
    throw Exception('تعذر تحميل الإذاعات (${res.statusCode})');
  }
  final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  final list = ((body['radios'] as List?) ?? [])
      .map((r) => RadioStation(
            id: r['id'] as int? ?? 0,
            name: (r['name'] as String? ?? '').trim(),
            url: r['url'] as String? ?? '',
          ))
      .where((r) => r.url.isNotEmpty)
      .toList();
  // نقدّم الإذاعات الأشهر أولاً (مكة، المدينة، الإذاعة العامة).
  const priority = ['مكة', 'المدينة', 'نغم', 'القرآن الكريم', 'مباشر'];
  int rank(RadioStation r) {
    for (var i = 0; i < priority.length; i++) {
      if (r.name.contains(priority[i])) return i;
    }
    return priority.length;
  }

  list.sort((a, b) => rank(a).compareTo(rank(b)));
  return list;
}

final radiosProvider = FutureProvider<List<RadioStation>>((ref) async {
  return _fetchRadios();
});

/// توقيتات الآيات لمصحف معيّن — لتظليل الآية أثناء الاستماع.
/// يعيد قائمة (رقم الآية، بداية بالمللي ثانية) أو فارغة إن لم تتوفر.
final Map<String, List<(int, int)>> _timingCache = {};

Future<List<(int, int)>> fetchAyatTiming(int readId, int surah) async {
  final key = '$readId:$surah';
  final cached = _timingCache[key];
  if (cached != null) return cached;
  try {
    final res = await http
        .get(Uri.parse(
            'https://www.mp3quran.net/api/v3/ayat_timing?surah=$surah&read=$readId'))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) return const [];
    final list = jsonDecode(utf8.decode(res.bodyBytes)) as List;
    final timing = <(int, int)>[
      for (final t in list)
        ((t['ayah'] as num).toInt(), (t['start_time'] as num).toInt()),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    _timingCache[key] = timing;
    return timing;
  } catch (_) {
    return const [];
  }
}

/// القراء المختارون — قائمة منتقاة لأهل السنة تُعرض في الواجهة الرئيسية.
/// (تُدار لاحقاً من لوحة التحكم)
const List<String> kFeaturedReciterNames = [
  'مشاري',
  'السديس',
  'الشريم',
  'المعيقلي',
  'الحصري',
  'عبدالباسط',
  'عبد الباسط',
  'المنشاوي',
  'ياسر الدوسري',
  'الغامدي',
  'العجمي',
];

List<Reciter> featuredReciters(List<Reciter> all) {
  final result = <Reciter>[];
  for (final key in kFeaturedReciterNames) {
    for (final r in all) {
      if (r.name.contains(key) &&
          !result.any((x) => x.id == r.id) &&
          r.defaultMoshaf != null) {
        result.add(r);
        break;
      }
    }
  }
  return result;
}

/// يعثر على قارئ بالاسم مع توفر كل سور القائمة عنده.
Reciter? findReciterFor(List<Reciter> all, String nameContains,
    {List<int> requiredSurahs = const []}) {
  for (final r in all) {
    if (!r.name.contains(nameContains)) continue;
    final m = r.defaultMoshaf;
    if (m == null) continue;
    if (requiredSurahs.every(m.surahs.contains)) return r;
  }
  return null;
}

/// قوائم «حالات ومزاج» — سور منتقاة تُشغَّل بقارئ هادئ.
class MoodPlaylist {
  final String id;
  final String title;
  final String subtitle;
  final List<int> surahs;
  final String preferredReciter;

  const MoodPlaylist({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.surahs,
    required this.preferredReciter,
  });
}

const List<MoodPlaylist> kMoodPlaylists = [
  MoodPlaylist(
    id: 'sleep',
    title: 'تلاوات هادئة للنوم',
    subtitle: 'سكينة قبل النوم',
    surahs: [67, 32, 56, 55, 73, 78, 89, 94],
    preferredReciter: 'مشاري',
  ),
  MoodPlaylist(
    id: 'focus',
    title: 'تركيز وعمل عميق',
    subtitle: 'تلاوات تعين على التركيز',
    surahs: [18, 19, 20, 12, 13, 14],
    preferredReciter: 'الحصري',
  ),
  MoodPlaylist(
    id: 'morning',
    title: 'إشراقة الصباح',
    subtitle: 'ابدأ يومك بالقرآن',
    surahs: [1, 36, 93, 94, 91, 92, 95],
    preferredReciter: 'المعيقلي',
  ),
  MoodPlaylist(
    id: 'evening',
    title: 'تأمل المساء',
    subtitle: 'ختام اليوم بخشوع',
    surahs: [57, 59, 62, 64, 89, 67],
    preferredReciter: 'السديس',
  ),
];

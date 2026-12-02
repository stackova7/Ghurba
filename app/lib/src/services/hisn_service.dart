import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../data/adhkar.dart';

/// كتاب حصن المسلم كاملاً (132 باباً) من الموقع الرسمي hisnmuslim.com —
/// يُحمَّل عند أول فتح ثم يُخزن على الجهاز ويعمل دون اتصال.
class HisnChapter {
  final int id;
  final String title;

  const HisnChapter(this.id, this.title);
}

Future<File?> _cacheFile(String name) async {
  if (kIsWeb) return null;
  try {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/hisn');
    if (!await folder.exists()) await folder.create(recursive: true);
    return File('${folder.path}/$name.json');
  } catch (_) {
    return null;
  }
}

/// حصن المسلم كاملاً مضمّن كأصل — مفاتيحه هي أسماء التخزين ('chapters'، 'chapter_1'…).
Map<String, dynamic>? _hisnBundle;
bool _hisnBundleTried = false;

Future<dynamic> _fromBundle(String cacheName) async {
  if (!_hisnBundleTried) {
    _hisnBundleTried = true;
    try {
      final raw = await rootBundle.loadString('assets/adhkar/hisn.json');
      _hisnBundle = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      _hisnBundle = null;
    }
  }
  return _hisnBundle?[cacheName];
}

Future<dynamic> _getJson(String url, String cacheName) async {
  // 1) الأصل المضمّن — يعمل دون إنترنت من أول تشغيل.
  final bundled = await _fromBundle(cacheName);
  if (bundled != null) return bundled;

  // 2) احتياط: التخزين المحلي ثم الشبكة.
  final file = await _cacheFile(cacheName);
  if (file != null && await file.exists()) {
    try {
      return jsonDecode(await file.readAsString());
    } catch (_) {}
  }
  final res = await http
      .get(Uri.parse(url))
      .timeout(const Duration(seconds: 25));
  if (res.statusCode != 200) throw Exception('تعذر التحميل');
  final body = jsonDecode(utf8.decode(res.bodyBytes));
  if (file != null) {
    try {
      await file.writeAsString(jsonEncode(body));
    } catch (_) {}
  }
  return body;
}

/// أبواب الكتاب.
final hisnChaptersProvider = FutureProvider<List<HisnChapter>>((ref) async {
  final body = await _getJson(
      'https://www.hisnmuslim.com/api/ar/husn_ar.json', 'chapters');
  final list = (body as Map<String, dynamic>).values.first as List;
  return [
    for (final c in list) HisnChapter(c['ID'] as int, c['TITLE'] as String),
  ];
});

/// تنظيف نص الذكر: أقواس الموقع (( )) → « ».
String _cleanText(String s) => s
    .replaceAll('((', '«')
    .replaceAll('))', '»')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// عناصر باب واحد كتصنيف قابل للعرض في شاشة الأذكار المعتادة.
final hisnChapterProvider =
    FutureProvider.family<ZikrCategory, HisnChapter>((ref, chapter) async {
  final body = await _getJson(
      'https://www.hisnmuslim.com/api/ar/${chapter.id}.json',
      'chapter_${chapter.id}');
  final list = (body as Map<String, dynamic>).values.first as List;
  return ZikrCategory(
    id: 'hisn_${chapter.id}',
    title: chapter.title,
    icon: Icons.auto_stories_outlined,
    items: [
      for (final item in list)
        Zikr(
          id: 'hisn_${chapter.id}_${item['ID']}',
          text: _cleanText(item['ARABIC_TEXT'] as String? ?? ''),
          count: (item['REPEAT'] as num?)?.toInt() ?? 1,
          source: 'حصن المسلم — ${chapter.title}',
          directAudioUrl: (item['AUDIO'] as String?)
              ?.replaceFirst('http://', 'https://'),
        ),
    ],
  );
});

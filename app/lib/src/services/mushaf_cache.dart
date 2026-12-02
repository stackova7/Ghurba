import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// صور صفحات مصحف المدينة (604 صفحات) — مشروع «آيات» بجامعة الملك سعود،
/// وهو المصحف الإلكتروني المعتمد على طبعة مجمع الملك فهد.
/// تُحمَّل الصفحة عند أول عرض ثم تُحفظ على الجهاز وتعمل دون اتصال.
class MushafCache {
  static String pageUrl(int page) =>
      'https://quran.ksu.edu.sa/png_big/$page.png';

  static Directory? _dir;

  static Future<Directory?> _folder() async {
    if (kIsWeb) return null;
    if (_dir != null) return _dir;
    try {
      final docs = await getApplicationDocumentsDirectory();
      final folder = Directory('${docs.path}/mushaf');
      if (!await folder.exists()) await folder.create(recursive: true);
      _dir = folder;
      return folder;
    } catch (_) {
      return null;
    }
  }

  static Future<File?> cachedFile(int page) async {
    final folder = await _folder();
    if (folder == null) return null;
    final file = File('${folder.path}/$page.png');
    return await file.exists() ? file : null;
  }

  /// يعيد ملف الصفحة — من القرص إن وُجد وإلا يحمّله ويحفظه.
  static Future<File> pageFile(int page) async {
    final cached = await cachedFile(page);
    if (cached != null) return cached;

    final res = await http
        .get(Uri.parse(pageUrl(page)))
        .timeout(const Duration(seconds: 30));
    if (res.statusCode != 200 || res.bodyBytes.isEmpty) {
      throw Exception('تعذر تحميل الصفحة $page');
    }
    final folder = await _folder();
    if (folder == null) throw Exception('التخزين غير متاح');
    final file = File('${folder.path}/$page.png');
    await file.writeAsBytes(res.bodyBytes);
    return file;
  }

  /// تحميل مسبق للصفحات المجاورة (دون انتظار).
  static void prefetch(int page) {
    for (final p in [page - 1, page + 1, page + 2]) {
      if (p >= 1 && p <= 604) {
        pageFile(p).catchError((_) => File(''));
      }
    }
  }

  /// عدد الصفحات المحفوظة وحجمها بالبايت.
  static Future<(int, int)> cacheStats() async {
    final folder = await _folder();
    if (folder == null) return (0, 0);
    var count = 0;
    var bytes = 0;
    await for (final f in folder.list()) {
      if (f is File && f.path.endsWith('.png')) {
        count++;
        bytes += await f.length();
      }
    }
    return (count, bytes);
  }
}

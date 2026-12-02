import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// سجل أعطال محلي — يلتقط الأخطاء غير المعالجة ويحفظها على الجهاز
/// ليمكن تشخيص المشاكل حتى بلا خدمة سحابية.
class CrashLog {
  static const _maxBytes = 200 * 1024; // 200KB حداً أقصى

  static Future<File?> _file() async {
    if (kIsWeb) return null;
    try {
      final dir = await getApplicationDocumentsDirectory();
      return File('${dir.path}/crash_log.txt');
    } catch (_) {
      return null;
    }
  }

  static Future<void> record(Object error, StackTrace? stack) async {
    try {
      final file = await _file();
      if (file == null) return;
      final now = DateTime.now().toIso8601String();
      final entry = StringBuffer()
        ..writeln('==== $now ====')
        ..writeln(error.toString())
        ..writeln(stack?.toString().split('\n').take(15).join('\n') ?? '')
        ..writeln();
      await file.writeAsString(entry.toString(), mode: FileMode.append);
      // قصّ الملف إن تضخم — نبقي النصف الأحدث.
      if (await file.length() > _maxBytes) {
        final content = await file.readAsString();
        await file
            .writeAsString(content.substring(content.length ~/ 2));
      }
    } catch (_) {}
  }

  static Future<String> read() async {
    try {
      final file = await _file();
      if (file == null || !await file.exists()) return '';
      return await file.readAsString();
    } catch (_) {
      return '';
    }
  }

  static Future<void> clear() async {
    try {
      final file = await _file();
      if (file != null && await file.exists()) await file.delete();
    } catch (_) {}
  }
}

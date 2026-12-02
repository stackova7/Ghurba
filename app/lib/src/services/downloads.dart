import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// تحميل التلاوات للاستماع دون اتصال.
/// الملفات تُخزن في مستندات التطبيق: audio/{moshafId}_{surah}.mp3
class DownloadedTrack {
  final String key;
  final String title;
  final String reciter;
  final String path;
  final int bytes;

  const DownloadedTrack({
    required this.key,
    required this.title,
    required this.reciter,
    required this.path,
    required this.bytes,
  });
}

class DownloadsState {
  /// key → نسبة التقدم (0..1) للتحميلات الجارية.
  final Map<String, double> inProgress;

  /// key → مسار الملف للتحميلات المكتملة.
  final Map<String, String> completed;

  const DownloadsState({
    this.inProgress = const {},
    this.completed = const {},
  });

  bool isDownloaded(String key) => completed.containsKey(key);
  bool isDownloading(String key) => inProgress.containsKey(key);

  DownloadsState copyWith({
    Map<String, double>? inProgress,
    Map<String, String>? completed,
  }) {
    return DownloadsState(
      inProgress: inProgress ?? this.inProgress,
      completed: completed ?? this.completed,
    );
  }
}

class DownloadsNotifier extends Notifier<DownloadsState> {
  static String trackKey(int moshafId, int surah) => '${moshafId}_$surah';

  @override
  DownloadsState build() {
    _restore();
    return const DownloadsState();
  }

  Future<Directory?> _folder() async {
    if (kIsWeb) return null;
    try {
      final docs = await getApplicationDocumentsDirectory();
      final folder = Directory('${docs.path}/audio');
      if (!await folder.exists()) await folder.create(recursive: true);
      return folder;
    } catch (_) {
      return null;
    }
  }

  /// استرجاع قائمة الملفات المحملة سابقاً عند فتح التطبيق.
  Future<void> _restore() async {
    final folder = await _folder();
    if (folder == null) return;
    final completed = <String, String>{};
    await for (final f in folder.list()) {
      if (f is File && f.path.endsWith('.mp3')) {
        final name = f.uri.pathSegments.last.replaceAll('.mp3', '');
        completed[name] = f.path;
      }
    }
    state = state.copyWith(completed: completed);
  }

  /// مسار الملف المحلي إن كان محملاً.
  String? localPath(int moshafId, int surah) =>
      state.completed[trackKey(moshafId, surah)];

  Future<void> download({
    required int moshafId,
    required int surah,
    required String url,
  }) async {
    final key = trackKey(moshafId, surah);
    if (state.isDownloaded(key) || state.isDownloading(key)) return;
    final folder = await _folder();
    if (folder == null) return;

    state = state.copyWith(inProgress: {...state.inProgress, key: 0});
    final file = File('${folder.path}/$key.mp3');
    try {
      final request = http.Request('GET', Uri.parse(url));
      final response =
          await request.send().timeout(const Duration(minutes: 5));
      if (response.statusCode != 200) throw Exception('HTTP error');
      final total = response.contentLength ?? 0;
      var received = 0;
      final sink = file.openWrite();
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) {
          state = state.copyWith(
              inProgress: {...state.inProgress, key: received / total});
        }
      }
      await sink.close();

      final progress = {...state.inProgress}..remove(key);
      state = state.copyWith(
        inProgress: progress,
        completed: {...state.completed, key: file.path},
      );
    } catch (_) {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
      final progress = {...state.inProgress}..remove(key);
      state = state.copyWith(inProgress: progress);
    }
  }

  Future<void> delete(String key) async {
    final path = state.completed[key];
    if (path != null) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
    final completed = {...state.completed}..remove(key);
    state = state.copyWith(completed: completed);
  }

  /// قائمة التحميلات مع أحجامها (للعرض في شاشة الإدارة).
  Future<List<DownloadedTrack>> listAll(
      String Function(String key) describe) async {
    final result = <DownloadedTrack>[];
    for (final entry in state.completed.entries) {
      var bytes = 0;
      try {
        bytes = await File(entry.value).length();
      } catch (_) {}
      result.add(DownloadedTrack(
        key: entry.key,
        title: describe(entry.key),
        reciter: '',
        path: entry.value,
        bytes: bytes,
      ));
    }
    return result;
  }
}

final downloadsProvider =
    NotifierProvider<DownloadsNotifier, DownloadsState>(
        DownloadsNotifier.new);

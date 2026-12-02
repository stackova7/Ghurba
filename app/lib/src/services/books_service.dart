import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// تنزيل كتب PDF وحفظها على الجهاز للقراءة دون اتصال.
class BooksState {
  final Map<String, double> inProgress; // id → نسبة التقدم
  final Map<String, String> completed; // id → مسار الملف

  const BooksState({this.inProgress = const {}, this.completed = const {}});

  bool isDownloaded(String id) => completed.containsKey(id);
  bool isDownloading(String id) => inProgress.containsKey(id);

  BooksState copyWith({
    Map<String, double>? inProgress,
    Map<String, String>? completed,
  }) =>
      BooksState(
        inProgress: inProgress ?? this.inProgress,
        completed: completed ?? this.completed,
      );
}

class BooksNotifier extends Notifier<BooksState> {
  @override
  BooksState build() {
    _restore();
    return const BooksState();
  }

  Future<Directory?> _folder() async {
    if (kIsWeb) return null;
    try {
      final docs = await getApplicationDocumentsDirectory();
      final folder = Directory('${docs.path}/books');
      if (!await folder.exists()) await folder.create(recursive: true);
      return folder;
    } catch (_) {
      return null;
    }
  }

  Future<void> _restore() async {
    final folder = await _folder();
    if (folder == null) return;
    final completed = <String, String>{};
    await for (final f in folder.list()) {
      if (f is File && f.path.endsWith('.pdf')) {
        final id = f.uri.pathSegments.last.replaceAll('.pdf', '');
        completed[id] = f.path;
      }
    }
    state = state.copyWith(completed: completed);
  }

  String? localPath(String id) => state.completed[id];

  Future<void> download(String id, String url) async {
    if (state.isDownloaded(id) || state.isDownloading(id)) return;
    final folder = await _folder();
    if (folder == null) return;

    state = state.copyWith(inProgress: {...state.inProgress, id: 0});
    final file = File('${folder.path}/$id.pdf');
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
              inProgress: {...state.inProgress, id: received / total});
        }
      }
      await sink.close();

      final progress = {...state.inProgress}..remove(id);
      state = state.copyWith(
        inProgress: progress,
        completed: {...state.completed, id: file.path},
      );
    } catch (_) {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
      final progress = {...state.inProgress}..remove(id);
      state = state.copyWith(inProgress: progress);
    }
  }

  Future<void> delete(String id) async {
    final path = state.completed[id];
    if (path != null) {
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    final completed = {...state.completed}..remove(id);
    state = state.copyWith(completed: completed);
  }
}

final booksProvider =
    NotifierProvider<BooksNotifier, BooksState>(BooksNotifier.new);

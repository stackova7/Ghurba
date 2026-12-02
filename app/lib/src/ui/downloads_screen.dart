import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/surahs.dart';
import '../services/downloads.dart';
import '../services/mp3quran.dart';
import '../services/player.dart';
import '../l10n.dart';
import '../theme.dart';
import 'widgets.dart';

/// إدارة التحميلات دون اتصال.
class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  /// وصف المقطع من مفتاحه {moshafId}_{surah}.
  (String, String) _describe(String key, List<Reciter> reciters) {
    final parts = key.split('_');
    final moshafId = int.tryParse(parts.first) ?? 0;
    final surahNum = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final surahName = surahNum >= 1 && surahNum <= 114
        ? 'سورة ${kSurahs[surahNum - 1].name}'
        : 'تلاوة';
    for (final r in reciters) {
      for (final m in r.moshafs) {
        if (m.id == moshafId) return (surahName, r.name);
      }
    }
    return (surahName, '');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final downloads = ref.watch(downloadsProvider);
    final reciters = ref.watch(recitersProvider).value ?? const <Reciter>[];
    final keys = downloads.completed.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
          title: Text(tr('التحميلات دون اتصال', 'Offline Downloads'))),
      body: keys.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.download_outlined,
                      size: 56, color: c.textDim),
                  const SizedBox(height: 12),
                  Text('لا تحميلات بعد', style: TextStyle(color: c.text)),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 8),
                    child: Text(
                      'من شاشة أي قارئ اضغط ⬇ بجانب السورة لتحميلها والاستماع إليها دون إنترنت',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: c.textDim),
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: keys.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final key = keys[i];
                final path = downloads.completed[key]!;
                final (title, reciter) = _describe(key, reciters);
                return ListTile(
                  leading: Icon(Icons.audio_file_outlined, color: c.gold),
                  title: Text(title, style: TextStyle(color: c.text)),
                  subtitle: Text(reciter,
                      style: TextStyle(fontSize: 12, color: c.textDim)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon:
                            Icon(Icons.play_circle_outline, color: c.gold),
                        onPressed: () =>
                            ref.read(playerProvider.notifier).playQueue([
                          Track(url: path, title: title, subtitle: reciter),
                        ]),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, color: c.danger),
                        onPressed: () => ref
                            .read(downloadsProvider.notifier)
                            .delete(key),
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: const SafeArea(child: MiniPlayer()),
    );
  }
}

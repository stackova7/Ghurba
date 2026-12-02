import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import '../services/downloads.dart';
import '../services/player.dart';
import '../theme.dart';
import 'widgets.dart';

String _fmt(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  final mm = m.toString().padLeft(2, '0');
  final ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$m:$ss';
}

/// شاشة «التشغيل الآن» الكاملة — مطابقة للتصميم.
class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final state = ref.watch(playerProvider);
    final controller = ref.read(playerProvider.notifier);
    final track = state.current;

    if (track == null) {
      // انتهى التشغيل وأُغلق المشغل.
      return Scaffold(
        appBar: AppBar(),
        body: Center(
            child:
                Text('لا يوجد تشغيل حالياً', style: TextStyle(color: c.textDim))),
      );
    }

    final nextTrack = state.index + 1 < state.queue.length
        ? state.queue[state.index + 1]
        : null;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        // RTL: سهم الإغلاق في البداية (يمين) والقائمة في النهاية (يسار).
        leading: IconButton(
          icon: Icon(Icons.keyboard_arrow_down, color: c.gold, size: 30),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('غـرباء',
                style: GoogleFonts.amiri(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: c.gold)),
            Text('G h u r b a',
                style: TextStyle(
                    fontSize: 8, letterSpacing: 3, color: c.goldLight)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: c.gold),
            onPressed: () => _showQueue(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                Text('التشغيل الآن',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: c.text)),
                Text('استمع بقلبك، وتدبر بآيات الله',
                    style: TextStyle(fontSize: 13, color: c.textDim)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // الغلاف الدائري
          GhurbaCard(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: c.gold, width: 1.5),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/art/player_art.png',
                    width: 240,
                    height: 240,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // العنوان والقارئ
          Center(
            child: Column(
              children: [
                Text(track.title,
                    style: GoogleFonts.amiri(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: c.text)),
                Text(track.subtitle,
                    style: TextStyle(fontSize: 15, color: c.textDim)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // شريط التقدم
          StreamBuilder<Duration>(
            stream: controller.player.positionStream,
            builder: (context, snap) {
              final pos = snap.data ?? Duration.zero;
              final dur = controller.player.duration ?? Duration.zero;
              return forceLtr(Column(
                children: [
                  SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 3,
                      activeTrackColor: c.gold,
                      inactiveTrackColor: c.card,
                      thumbColor: c.goldLight,
                      thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 7),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 14),
                    ),
                    child: Slider(
                      value: dur.inMilliseconds == 0
                          ? 0
                          : (pos.inMilliseconds / dur.inMilliseconds)
                              .clamp(0.0, 1.0),
                      onChanged: (v) => controller.player.seek(Duration(
                          milliseconds:
                              (dur.inMilliseconds * v).round())),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_fmt(pos),
                            style:
                                TextStyle(fontSize: 12, color: c.textDim)),
                        Text(_fmt(dur),
                            style:
                                TextStyle(fontSize: 12, color: c.textDim)),
                      ],
                    ),
                  ),
                ],
              ));
            },
          ),
          const SizedBox(height: 8),

          // أزرار التحكم — تبقى يسار→يمين (اصطلاح مشغلات الصوت العالمي)
          forceLtr(Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                iconSize: 34,
                icon: Icon(Icons.skip_previous, color: c.text),
                onPressed: controller.previous,
              ),
              IconButton(
                iconSize: 36,
                icon: Icon(Icons.replay_10, color: c.gold),
                onPressed: () =>
                    controller.seekBy(const Duration(seconds: -10)),
              ),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: c.gold, width: 2),
                  color: c.card,
                ),
                child: IconButton(
                  iconSize: 44,
                  padding: const EdgeInsets.all(14),
                  icon: state.loading
                      ? SizedBox(
                          width: 44,
                          height: 44,
                          child: CircularProgressIndicator(
                              strokeWidth: 3, color: c.gold))
                      : Icon(state.playing ? Icons.pause : Icons.play_arrow,
                          color: c.goldLight),
                  onPressed: controller.toggle,
                ),
              ),
              IconButton(
                iconSize: 36,
                icon: Icon(Icons.forward_10, color: c.gold),
                onPressed: () =>
                    controller.seekBy(const Duration(seconds: 10)),
              ),
              IconButton(
                iconSize: 34,
                icon: Icon(Icons.skip_next, color: c.text),
                onPressed: controller.next,
              ),
            ],
          )),
          const SizedBox(height: 16),

          // تحميل — قائمة التشغيل — تكرار
          ltr(Row(
            children: [
              Expanded(child: _DownloadButton(track: track)),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionChipButton(
                  icon: Icons.queue_music,
                  label: 'قائمة التشغيل',
                  onTap: () => _showQueue(context, ref),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StreamBuilder<LoopMode>(
                  stream: controller.player.loopModeStream,
                  builder: (context, snap) {
                    final looping = (snap.data ?? LoopMode.off) != LoopMode.off;
                    return _ActionChipButton(
                      icon: Icons.repeat,
                      label: 'تكرار',
                      active: looping,
                      onTap: () => controller.player
                          .setLoopMode(looping ? LoopMode.off : LoopMode.one),
                    );
                  },
                ),
              ),
            ],
          )),
          const SizedBox(height: 16),

          // التالي
          if (nextTrack != null)
            GhurbaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.playlist_play, size: 20, color: c.goldLight),
                      const SizedBox(width: 6),
                      Text('التالي',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: c.text)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ltr(Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset('assets/art/next_thumb.png',
                            width: 86, height: 56, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(nextTrack.title,
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: c.text)),
                            Text(nextTrack.subtitle,
                                style: TextStyle(
                                    fontSize: 12, color: c.textDim)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.play_circle_outline, color: c.gold),
                        onPressed: () =>
                            controller.playAt(state.index + 1),
                      ),
                    ],
                  )),
                ],
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showQueue(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final state = sheetRef.watch(playerProvider);
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: state.queue.length,
            itemBuilder: (ctx, i) {
              final t = state.queue[i];
              final current = i == state.index;
              return ListTile(
                leading: Icon(
                  current ? Icons.graphic_eq : Icons.music_note_outlined,
                  color: current ? c.green : c.textDim,
                ),
                title: Text(t.title,
                    style: TextStyle(
                        color: current ? c.goldLight : c.text,
                        fontWeight:
                            current ? FontWeight.bold : FontWeight.normal)),
                subtitle: Text(t.subtitle,
                    style: TextStyle(fontSize: 12, color: c.textDim)),
                onTap: () {
                  sheetRef.read(playerProvider.notifier).playAt(i);
                  Navigator.pop(ctx);
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const _ActionChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: active ? c.green : c.cardBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: active ? c.green : c.gold),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 12, color: active ? c.green : c.text)),
          ],
        ),
      ),
    );
  }
}

class _DownloadButton extends ConsumerWidget {
  final Track track;

  const _DownloadButton({required this.track});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloads = ref.watch(downloadsProvider);
    final canDownload = track.moshafId != null &&
        track.surah != null &&
        track.url.startsWith('http');
    final key = canDownload
        ? DownloadsNotifier.trackKey(track.moshafId!, track.surah!)
        : '';
    final downloaded = key.isNotEmpty && downloads.isDownloaded(key);
    final downloading = key.isNotEmpty && downloads.isDownloading(key);

    return _ActionChipButton(
      icon: downloaded
          ? Icons.download_done
          : downloading
              ? Icons.downloading
              : Icons.download_outlined,
      label: downloaded
          ? 'تم التحميل'
          : downloading
              ? 'جارٍ…'
              : 'تحميل',
      active: downloaded,
      onTap: () {
        if (!canDownload) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('هذا المقطع لا يدعم التحميل')));
          return;
        }
        if (downloaded || downloading) return;
        ref.read(downloadsProvider.notifier).download(
              moshafId: track.moshafId!,
              surah: track.surah!,
              url: track.url,
            );
      },
    );
  }
}

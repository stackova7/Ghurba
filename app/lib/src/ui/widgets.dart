import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/reciter_photos.dart';
import '../l10n.dart';
import '../services/player.dart';
import '../theme.dart';
import 'player_screen.dart';

/// تمرير مباشر — كل الواجهة تتبع اتجاه RTL العربي الطبيعي.
/// (أُبقيت الدالة لتقليل التعديلات بعد اعتماد RTL الكامل)
Widget ltr(Widget child) => child;

/// للعناصر التي تبقى يسار-يمين عالمياً (شريط تقدم المشغل وأزرار التحكم).
Widget forceLtr(Widget child) =>
    Directionality(textDirection: TextDirection.ltr, child: child);

/// جرس الإشعارات مع النقطة الذهبية — يسار الشريط كما في التصميم.
Widget _bellButton(BuildContext context) {
  final c = context.gc;
  return IconButton(
    icon: Stack(
      children: [
        Icon(Icons.notifications_none, color: c.gold),
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            width: 8,
            height: 8,
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: c.gold),
          ),
        ),
      ],
    ),
    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('لا إشعارات جديدة')),
    ),
  );
}

/// شريط علوي موحد كما في التصميم: الجرس يساراً — الشعار وسطاً — الإعدادات يميناً.
PreferredSizeWidget ghurbaAppBar(
  BuildContext context, {
  VoidCallback? onSettings,
  IconData rightIcon = Icons.settings_outlined,
  Widget? titleOverride,
}) {
  final c = context.gc;
  return AppBar(
    automaticallyImplyLeading: false,
    // في واجهة RTL: actions تظهر يساراً وleading يميناً — نطابق الصور.
    leading: IconButton(
      icon: Icon(rightIcon, color: c.gold),
      onPressed: onSettings,
    ),
    title: titleOverride ??
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('غـرباء',
                style: GoogleFonts.amiri(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: c.gold)),
            Text('G h u r b a',
                style: TextStyle(
                    fontSize: 9, letterSpacing: 3, color: c.goldLight)),
          ],
        ),
    actions: [_bellButton(context)],
  );
}

/// بطاقة بهوية غرباء (حدود ذهبية، زوايا كبيرة).
class GhurbaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;

  /// لون حد مخصص (مثل تظليل الآية المتلوة).
  final Color? borderColor;

  const GhurbaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.gradient,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            color: gradient == null ? c.card : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: borderColor ?? c.cardBorder,
                width: borderColor != null ? 1.8 : 1),
            boxShadow: [
              BoxShadow(
                // ظل أخف في الوضع الفاتح
                color: Colors.black.withValues(
                    alpha: Theme.of(context).brightness ==
                            Brightness.dark
                        ? 0.18
                        : 0.07),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// عنوان قسم مع نجمة ذهبية وزر «عرض الكل» اختياري.
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(Icons.auto_awesome, size: 16, color: c.gold),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold, color: c.text)),
          const Spacer(),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: Text('عرض الكل',
                  style: TextStyle(color: c.goldLight, fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

/// دائرة ذهبية بحرف/اسم — بديل صور القراء.
class CalligraphyCircle extends StatelessWidget {
  final String text;
  final double size;

  const CalligraphyCircle({super.key, required this.text, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    // ميدالية بحلقتين ذهبيتين كما في التصميم.
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.05),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: c.cardBorder, width: 1),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [c.surface, c.card],
          ),
          border: Border.all(color: c.gold, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.amiri(
            fontSize: size * 0.28,
            fontWeight: FontWeight.bold,
            color: c.goldLight,
          ),
        ),
      ),
    );
  }
}

/// صور القراء المضمّنة (من ويكيبيديا — تراخيص حرة).
/// المطابقة بجزء من الاسم؛ من لا صورة له يظهر بالميدالية الذهبية.
const Map<String, String> _reciterPhotos = {
  'مشاري': 'afasy',
  'السديس': 'sudais',
  'الشريم': 'shuraim',
  'المعيقلي': 'muaiqly',
  'الحصري': 'husary',
  'المنشاوي': 'minshawi',
  'ياسر الدوسري': 'dosari',
  'سعد الغامدي': 'ghamdi',
  'العجمي': 'ajmi',
};

String? reciterPhotoAsset(String name) {
  // أولاً: الخريطة المولّدة (مطابقة تامة لاسم القارئ في mp3quran).
  final generated = kReciterPhotoFiles[name.trim()];
  if (generated != null) return 'assets/reciters/$generated';
  // ثم القائمة اليدوية للقراء المشهورين (مطابقة جزئية).
  for (final entry in _reciterPhotos.entries) {
    if (name.contains(entry.key)) {
      return 'assets/reciters/${entry.value}.jpg';
    }
  }
  return null;
}

/// صورة قارئ دائرية بإطار ذهبي — كما في التصميم.
class ReciterAvatar extends StatelessWidget {
  final String name;
  final double size;

  const ReciterAvatar({super.key, required this.name, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final asset = reciterPhotoAsset(name);
    if (asset == null) {
      return CalligraphyCircle(text: name.characters.first, size: size);
    }
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.04),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: c.gold, width: 1.5),
      ),
      child: ClipOval(
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) =>
              CalligraphyCircle(text: name.characters.first, size: size),
        ),
      ),
    );
  }
}

String _miniFmt(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// مشغّل مصغّر يظهر أعلى شريط التنقل عند التشغيل.
/// لمسه يفتح المشغل الكامل، وسحبه جانباً يوقف التشغيل.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final state = ref.watch(playerProvider);
    final controller = ref.read(playerProvider.notifier);
    final track = state.current;
    if (track == null) return const SizedBox.shrink();

    // صورة القارئ إن عُرف، وإلا غلاف المسجد.
    final photo = reciterPhotoAsset(track.subtitle);

    return Dismissible(
      key: const ValueKey('mini_player'),
      direction: DismissDirection.horizontal,
      onDismissed: (_) => controller.stop(),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.card, c.surface],
          ),
          border: Border(top: BorderSide(color: c.gold, width: 0.8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                  alpha: Theme.of(context).brightness == Brightness.dark
                      ? 0.3
                      : 0.1),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // شريط التقدم
            StreamBuilder<Duration>(
              stream: controller.player.positionStream,
              builder: (context, snap) {
                final pos = snap.data ?? Duration.zero;
                final dur = controller.player.duration ?? Duration.zero;
                final value = dur.inMilliseconds == 0
                    ? 0.0
                    : (pos.inMilliseconds / dur.inMilliseconds)
                        .clamp(0.0, 1.0);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 3,
                    backgroundColor: c.surface,
                    color: c.gold,
                  ),
                );
              },
            ),
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const NowPlayingScreen()),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    // الغلاف
                    Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.gold, width: 1),
                      ),
                      child: ClipOval(
                        child: photo != null
                            ? Image.asset(photo,
                                width: 42, height: 42, fit: BoxFit.cover)
                            : Image.asset('assets/art/player_art.png',
                                width: 42, height: 42, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // العنوان والوقت الحي
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: c.text,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          StreamBuilder<Duration>(
                            stream: controller.player.positionStream,
                            builder: (context, snap) {
                              final pos = snap.data ?? Duration.zero;
                              final dur = controller.player.duration ??
                                  Duration.zero;
                              final isLive = track.url.startsWith('http') &&
                                  dur == Duration.zero &&
                                  !state.loading;
                              final time = isLive
                                  ? 'بث مباشر 🔴'
                                  : dur == Duration.zero
                                      ? ''
                                      : '${_miniFmt(pos)} / ${_miniFmt(dur)}';
                              return Text(
                                time.isEmpty
                                    ? track.subtitle
                                    : '${track.subtitle} · $time',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: c.textDim, fontSize: 11),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    // أزرار التحكم
                    if (state.loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          state.playing
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          color: c.gold,
                          size: 36,
                        ),
                        onPressed: controller.toggle,
                      ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.skip_next,
                          size: 22, color: c.textDim),
                      onPressed: controller.next,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.close, size: 20, color: c.textDim),
                      onPressed: controller.stop,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// حالة "لا يوجد اتصال" أنيقة موحّدة مع زر إعادة المحاولة —
/// تُستخدم في الشاشات التي تحتاج إنترنت (الصوتيات، الكتب…).
class OfflineRetry extends StatelessWidget {
  final VoidCallback onRetry;
  final String? message;
  const OfflineRetry({super.key, required this.onRetry, this.message});

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.surface,
                border: Border.all(color: c.cardBorder),
              ),
              child: Icon(Icons.wifi_off_rounded, size: 34, color: c.textDim),
            ),
            const SizedBox(height: 16),
            Text(
              message ??
                  tr('يحتاج هذا القسم اتصالاً بالإنترنت',
                      'This section needs an internet connection'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: c.text, fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              tr('تحقق من اتصالك ثم أعد المحاولة',
                  'Check your connection and try again'),
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textDim, fontSize: 12.5),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh, size: 18, color: c.gold),
              label: Text(tr('إعادة المحاولة', 'Retry'),
                  style: TextStyle(color: c.gold)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: c.gold),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

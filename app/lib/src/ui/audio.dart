import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/surahs.dart';
import '../prefs.dart';
import '../services/downloads.dart';
import '../services/mp3quran.dart';
import '../services/player.dart';
import '../services/remote_content.dart';
import '../l10n.dart';
import '../theme.dart';
import 'shell.dart';
import 'widgets.dart';

/// شاشة التلاوات المفضلة — قائمة تشغيل خاصة يبنيها المستخدم.
class FavRecitationsScreen extends ConsumerWidget {
  const FavRecitationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final favs = ref.watch(favRecitationsProvider);
    final reciters = ref.watch(recitersProvider).value ?? const <Reciter>[];

    // بناء رابط الصوت لكل تلاوة مفضلة من المصحف المطابق.
    String? urlFor(FavRecitation r) {
      for (final rec in reciters) {
        for (final m in rec.moshafs) {
          if (m.id == r.moshafId && m.surahs.contains(r.surah)) {
            return m.audioUrl(r.surah);
          }
        }
      }
      return null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('تلاواتي المفضلة', 'My Favorite Recitations')),
        actions: [
          if (favs.isNotEmpty)
            IconButton(
              tooltip: 'تشغيل الكل',
              icon: Icon(Icons.playlist_play, color: c.gold),
              onPressed: () {
                final queue = <Track>[];
                for (final r in favs) {
                  final url = urlFor(r);
                  if (url != null) {
                    queue.add(Track(
                        url: url,
                        title: 'سورة ${r.surahName}',
                        subtitle: r.reciter,
                        moshafId: r.moshafId,
                        surah: r.surah));
                  }
                }
                if (queue.isNotEmpty) {
                  ref.read(playerProvider.notifier).playQueue(queue);
                }
              },
            ),
        ],
      ),
      body: favs.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 56, color: c.textDim),
                  const SizedBox(height: 12),
                  Text('لا تلاوات مفضلة بعد',
                      style: TextStyle(color: c.text)),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 6),
                    child: Text(
                        'من شاشة أي قارئ اضغط ♡ بجانب السورة لحفظها هنا',
                        textAlign: TextAlign.center,
                        style:
                            TextStyle(fontSize: 13, color: c.textDim)),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: favs.length,
              itemBuilder: (ctx, i) {
                final r = favs[i];
                return ListTile(
                  leading: ReciterAvatar(name: r.reciter, size: 44),
                  title: Text('سورة ${r.surahName}',
                      style: TextStyle(color: c.text)),
                  subtitle: Text(r.reciter,
                      style: TextStyle(fontSize: 12, color: c.textDim)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.play_circle_outline,
                            color: c.gold),
                        onPressed: () {
                          final url = urlFor(r);
                          if (url == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'يحتاج اتصالاً لتحميل قائمة القراء')));
                            return;
                          }
                          ref.read(playerProvider.notifier).playQueue([
                            Track(
                                url: url,
                                title: 'سورة ${r.surahName}',
                                subtitle: r.reciter,
                                moshafId: r.moshafId,
                                surah: r.surah),
                          ]);
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.favorite, color: c.gold),
                        onPressed: () => ref
                            .read(favRecitationsProvider.notifier)
                            .toggle(r),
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

class AudioScreen extends ConsumerWidget {
  const AudioScreen({super.key});

  void _playSurahBy(WidgetRef ref, BuildContext context, Reciter reciter,
      int surah) {
    final moshaf = reciter.defaultMoshaf;
    if (moshaf == null || !moshaf.surahs.contains(surah)) return;
    final name = kSurahs.firstWhere((s) => s.number == surah).name;
    ref.read(playerProvider.notifier).playQueue([
      Track(
        url: moshaf.audioUrl(surah),
        title: 'سورة $name',
        subtitle: reciter.name,
        moshafId: moshaf.id,
        surah: surah,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final reciters = ref.watch(recitersProvider);
    final remoteAudio =
        ref.watch(remoteAudioProvider).value ?? const <RemoteAudioItem>[];

    return Scaffold(
      appBar: ghurbaAppBar(
        context,
        onSettings: () => ref.read(tabIndexProvider.notifier).set(4),
        titleOverride: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('الصوتيات',
                style: GoogleFonts.amiri(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: c.gold)),
            Text('A u d i o   H u b',
                style: TextStyle(
                    fontSize: 9, letterSpacing: 2, color: c.goldLight)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // تلاواتي المفضلة
          Consumer(builder: (ctx, favRef, _) {
            final favs = favRef.watch(favRecitationsProvider);
            if (favs.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GhurbaCard(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const FavRecitationsScreen())),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.cardBorder),
                      ),
                      child: Icon(Icons.favorite, color: c.gold),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('تلاواتي المفضلة',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: c.goldLight)),
                          Text('${arabicDigits(favs.length)} تلاوة محفوظة',
                              style: TextStyle(
                                  fontSize: 12, color: c.textDim)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_left, color: c.gold),
                  ],
                ),
              ),
            );
          }),

          // تلاوة مميزة
          reciters.when(
            loading: () => GhurbaCard(
              child: SizedBox(
                height: 140,
                child:
                    Center(child: CircularProgressIndicator(color: c.gold)),
              ),
            ),
            error: (e, _) => GhurbaCard(
              child: Column(
                children: [
                  Icon(Icons.wifi_off, color: c.textDim),
                  const SizedBox(height: 8),
                  Text('الصوتيات تحتاج اتصالاً بالإنترنت',
                      style: TextStyle(color: c.text)),
                  TextButton(
                    onPressed: () => ref.invalidate(recitersProvider),
                    child: Text('إعادة المحاولة',
                        style: TextStyle(color: c.gold)),
                  ),
                ],
              ),
            ),
            data: (all) {
              final afasy = findReciterFor(all, 'مشاري',
                  requiredSurahs: const [55]);
              final featured = featuredReciters(all);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (afasy != null)
                    GhurbaCard(
                      padding: EdgeInsets.zero,
                      child: SizedBox(
                        height: 190,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // مسجد الخلفية في الجهة اليسرى (النص يبدأ يميناً)
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              child: ShaderMask(
                                shaderCallback: (rect) => LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Colors.white,
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ).createShader(rect),
                                blendMode: BlendMode.dstIn,
                                child: Image.asset(
                                    'assets/art/bg_card_mosque.png',
                                    fit: BoxFit.cover,
                                    width: 210),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: ltr(Row(
                                children: [
                                  // لوحة سورة الرحمن يساراً كما في التصميم
                                  ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                    child: Image.asset(
                                        'assets/art/rahman_panel.png',
                                        width: 120,
                                        height: 162,
                                        fit: BoxFit.cover),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text('تلاوة مميزة',
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: c.goldLight)),
                                        const SizedBox(height: 2),
                                        Text('سورة الرحمن',
                                            style: GoogleFonts.amiri(
                                                fontSize: 27,
                                                fontWeight:
                                                    FontWeight.bold,
                                                color: c.text)),
                                        Text(afasy.name,
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: c.textDim)),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Icon(Icons.access_time,
                                                size: 15,
                                                color: c.green),
                                            const SizedBox(width: 5),
                                            Text('38:12',
                                                style: TextStyle(
                                                    fontSize: 13,
                                                    color: c.green)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    iconSize: 62,
                                    icon: Icon(Icons.play_circle_filled,
                                        color: c.gold),
                                    onPressed: () => _playSurahBy(
                                        ref, context, afasy, 55),
                                  ),
                                ],
                              )),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SectionHeader(
                    title: 'قراء مختارون',
                    onSeeAll: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const AllRecitersScreen()),
                    ),
                  ),
                  SizedBox(
                    height: 205,
                    // القائمة تبدأ من اليسار (العفاسي أولاً) كما في التصميم
                    child: ltr(ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: featured.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (ctx, i) {
                        final r = featured[i];
                        final photo = reciterPhotoAsset(r.name);
                        return SizedBox(
                          width: 140,
                          child: GhurbaCard(
                            padding: const EdgeInsets.all(10),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) =>
                                      ReciterScreen(reciter: r)),
                            ),
                            child: Column(
                              children: [
                                // صورة كبيرة تملأ أعلى البطاقة كما في التصميم
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: photo != null
                                      ? Image.asset(photo,
                                          width: 120,
                                          height: 118,
                                          fit: BoxFit.cover)
                                      : SizedBox(
                                          width: 120,
                                          height: 118,
                                          child: Center(
                                            child: CalligraphyCircle(
                                                text: r.name
                                                    .characters.first,
                                                size: 80),
                                          ),
                                        ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  r.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: c.text),
                                ),
                                const SizedBox(height: 4),
                                Icon(Icons.play_circle_outline,
                                    size: 20, color: c.gold),
                              ],
                            ),
                          ),
                        );
                      },
                    )),
                  ),
                  SectionHeader(title: tr('حالات ومزاج', 'Moods')),
                  for (final playlist in kMoodPlaylists)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GhurbaCard(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MoodPlaylistScreen(
                                playlist: playlist, reciters: all),
                          ),
                        ),
                        // الغلاف يساراً والمدة والسهم يميناً كما في التصميم
                        child: ltr(Row(
                          children: [
                            ClipOval(
                              child: Image.asset(
                                  'assets/art/mood_${playlist.id}.png',
                                  width: 62,
                                  height: 62,
                                  fit: BoxFit.cover),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(playlist.title,
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: c.text)),
                                  const SizedBox(height: 3),
                                  Text(
                                      '${arabicDigits(playlist.surahs.length)} تلاوة',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: c.textDim)),
                                ],
                              ),
                            ),
                            Icon(Icons.access_time,
                                size: 15, color: c.textDim),
                            const SizedBox(width: 5),
                            Text(_moodDuration(playlist.id),
                                style: TextStyle(
                                    fontSize: 13, color: c.textDim)),
                            const SizedBox(width: 8),
                            Icon(Icons.chevron_left, color: c.gold),
                          ],
                        )),
                      ),
                    ),
                  SectionHeader(title: tr('إذاعات مباشرة', 'Live Radio')),
                  Consumer(builder: (ctx, radioRef, _) {
                    final radios =
                        radioRef.watch(radiosProvider).value ??
                            const <RadioStation>[];
                    if (radios.isEmpty) {
                      return Text('تعذر تحميل الإذاعات',
                          style: TextStyle(
                              fontSize: 12, color: c.textDim));
                    }
                    return SizedBox(
                      height: 52,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            radios.length > 20 ? 20 : radios.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: 8),
                        itemBuilder: (ctx, i) {
                          final radio = radios[i];
                          return ActionChip(
                            avatar: Icon(Icons.sensors,
                                size: 18, color: c.green),
                            backgroundColor: c.card,
                            side: BorderSide(color: c.cardBorder),
                            label: Text(radio.name,
                                style: TextStyle(
                                    fontSize: 12, color: c.text)),
                            onPressed: () => ref
                                .read(playerProvider.notifier)
                                .playQueue([
                              Track(
                                  url: radio.url,
                                  title: radio.name,
                                  subtitle: 'بث مباشر 🔴'),
                            ]),
                          );
                        },
                      ),
                    );
                  }),
                ],
              );
            },
          ),

          // صوتيات مضافة من لوحة التحكم
          if (remoteAudio.isNotEmpty) ...[
            const SectionHeader(title: 'مختارات غرباء'),
            for (final item in remoteAudio)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GhurbaCard(
                  onTap: () => ref.read(playerProvider.notifier).playQueue([
                    Track(
                        url: item.url,
                        title: item.title,
                        subtitle: item.reciter),
                  ]),
                  child: Row(
                    children: [
                      Icon(Icons.play_circle_outline,
                          color: c.gold, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title,
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: c.text)),
                            Text(item.reciter,
                                style: TextStyle(
                                    fontSize: 12, color: c.textDim)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _moodDuration(String id) {
    switch (id) {
      case 'sleep':
        return '2:14:36';
      case 'focus':
        return '3:07:55';
      case 'morning':
        return '2:01:18';
      default:
        return '1:45:22';
    }
  }
}

/// كل القراء مع بحث.
class AllRecitersScreen extends ConsumerStatefulWidget {
  const AllRecitersScreen({super.key});

  @override
  ConsumerState<AllRecitersScreen> createState() =>
      _AllRecitersScreenState();
}

class _AllRecitersScreenState extends ConsumerState<AllRecitersScreen> {
  String _query = '';
  String _riwaya = 'الكل';

  /// الروايات المتواترة المتاحة في mp3quran.
  static const _riwayat = [
    'الكل',
    'حفص',
    'ورش',
    'قالون',
    'الدوري',
    'السوسي',
    'شعبة',
    'البزي',
    'قنبل',
    'خلف',
  ];

  /// مصحف القارئ المطابق للرواية المختارة (null إن لم يوجد).
  Moshaf? _moshafFor(Reciter r) {
    if (_riwaya == 'الكل') return r.defaultMoshaf;
    for (final m in r.moshafs) {
      if (m.name.contains(_riwaya)) return m;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final reciters = ref.watch(recitersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('كل القراء', 'All Reciters'))),
      body: reciters.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: c.gold)),
        error: (e, _) =>
            OfflineRetry(onRetry: () => ref.invalidate(recitersProvider)),
        data: (all) {
          var list = _query.trim().isEmpty
              ? all
              : all.where((r) => r.name.contains(_query.trim())).toList();
          if (_riwaya != 'الكل') {
            list = list.where((r) => _moshafFor(r) != null).toList();
          }
          return Column(
            children: [
              // فلتر الروايات
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _riwayat.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final riwaya = _riwayat[i];
                    final selected = _riwaya == riwaya;
                    return ChoiceChip(
                      label: Text(riwaya),
                      selected: selected,
                      selectedColor: c.card,
                      labelStyle: TextStyle(
                          fontSize: 12.5,
                          color: selected ? c.goldLight : c.textDim),
                      side: BorderSide(
                          color: selected ? c.gold : c.cardBorder),
                      onSelected: (_) =>
                          setState(() => _riwaya = riwaya),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: TextStyle(color: c.text),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن قارئ…',
                    hintStyle: TextStyle(color: c.textDim),
                    prefixIcon: Icon(Icons.search, color: c.textDim),
                    filled: true,
                    fillColor: c.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.cardBorder),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (ctx, i) {
                    final r = list[i];
                    final moshaf = _moshafFor(r) ?? r.defaultMoshaf;
                    return ListTile(
                      leading: ReciterAvatar(name: r.name, size: 44),
                      title: Text(r.name, style: TextStyle(color: c.text)),
                      subtitle: Text(moshaf?.name ?? '',
                          style:
                              TextStyle(fontSize: 12, color: c.textDim)),
                      trailing: Icon(Icons.chevron_left, color: c.textDim),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => ReciterScreen(
                                reciter: r, moshaf: moshaf)),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: const SafeArea(child: MiniPlayer()),
    );
  }
}

/// سور القارئ — بمصحف/رواية محددة أو الافتراضي.
class ReciterScreen extends ConsumerWidget {
  final Reciter reciter;
  final Moshaf? moshaf;

  const ReciterScreen({super.key, required this.reciter, this.moshaf});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final moshaf = this.moshaf ?? reciter.defaultMoshaf;
    final available = moshaf == null
        ? <Surah>[]
        : kSurahs.where((s) => moshaf.surahs.contains(s.number)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ReciterAvatar(name: reciter.name, size: 40),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reciter.name,
                    style: GoogleFonts.amiri(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: c.gold)),
                if (moshaf != null)
                  Text(moshaf.name,
                      style: TextStyle(fontSize: 11, color: c.textDim)),
              ],
            ),
          ],
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: available.length,
        itemBuilder: (ctx, i) {
          final s = available[i];
          final downloads = ref.watch(downloadsProvider);
          final key = moshaf == null
              ? ''
              : DownloadsNotifier.trackKey(moshaf.id, s.number);
          final downloaded = downloads.isDownloaded(key);
          final downloading = downloads.isDownloading(key);
          final isFav = moshaf != null &&
              ref.watch(favRecitationsProvider.select(
                  (list) => list.any((r) =>
                      r.moshafId == moshaf.id && r.surah == s.number)));
          return ListTile(
            leading:
                CalligraphyCircle(text: arabicDigits(s.number), size: 40),
            title: Text('سورة ${s.name}', style: TextStyle(color: c.text)),
            subtitle: Text(
                '${s.type} · ${arabicDigits(s.ayahs)} آية${downloaded ? ' · محمّلة ✓' : ''}',
                style: TextStyle(
                    fontSize: 12,
                    color: downloaded ? c.green : c.textDim)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'أضف لتلاواتي المفضلة',
                  icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: isFav ? c.gold : c.textDim),
                  onPressed: moshaf == null
                      ? null
                      : () => ref
                          .read(favRecitationsProvider.notifier)
                          .toggle(FavRecitation(
                              moshaf.id, s.number, reciter.name, s.name)),
                ),
                if (downloading)
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      value: downloads.inProgress[key],
                      color: c.green,
                    ),
                  )
                else
                  IconButton(
                    tooltip: downloaded
                        ? 'حذف من التحميلات'
                        : 'تحميل للاستماع دون اتصال',
                    icon: Icon(
                      downloaded
                          ? Icons.download_done
                          : Icons.download_outlined,
                      size: 22,
                      color: downloaded ? c.green : c.textDim,
                    ),
                    onPressed: () {
                      final notifier =
                          ref.read(downloadsProvider.notifier);
                      if (downloaded) {
                        notifier.delete(key);
                      } else if (moshaf != null) {
                        notifier.download(
                          moshafId: moshaf.id,
                          surah: s.number,
                          url: moshaf.audioUrl(s.number),
                        );
                      }
                    },
                  ),
                Icon(Icons.play_circle_outline, color: c.gold),
              ],
            ),
            onTap: () {
              final notifier = ref.read(downloadsProvider.notifier);
              // نفضّل الملف المحلي إن كان محملاً — يعمل دون اتصال.
              final queue = [
                for (final x in available.skip(i))
                  Track(
                    url: notifier.localPath(moshaf!.id, x.number) ??
                        moshaf.audioUrl(x.number),
                    title: 'سورة ${x.name}',
                    subtitle: reciter.name,
                    moshafId: moshaf.id,
                    surah: x.number,
                  ),
              ];
              ref.read(playerProvider.notifier).playQueue(queue);
            },
          );
        },
      ),
      bottomNavigationBar: const SafeArea(child: MiniPlayer()),
    );
  }
}

/// قائمة تشغيل حالة/مزاج.
class MoodPlaylistScreen extends ConsumerWidget {
  final MoodPlaylist playlist;
  final List<Reciter> reciters;

  const MoodPlaylistScreen(
      {super.key, required this.playlist, required this.reciters});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final reciter = findReciterFor(reciters, playlist.preferredReciter,
            requiredSurahs: playlist.surahs) ??
        findReciterFor(reciters, 'مشاري', requiredSurahs: playlist.surahs);
    final moshaf = reciter?.defaultMoshaf;

    List<Track> buildQueue(int from) => [
          for (final n in playlist.surahs.skip(from))
            Track(
              url: moshaf!.audioUrl(n),
              title:
                  'سورة ${kSurahs.firstWhere((s) => s.number == n).name}',
              subtitle: reciter!.name,
              moshafId: moshaf.id,
              surah: n,
            ),
        ];

    return Scaffold(
      appBar: AppBar(title: Text(playlist.title)),
      body: reciter == null || moshaf == null
          ? OfflineRetry(
              message: tr('تعذّر تجهيز القائمة', 'Could not prepare the list'),
              onRetry: () => ref.invalidate(recitersProvider))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GhurbaCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(playlist.subtitle,
                                style: TextStyle(
                                    fontSize: 13, color: c.textDim)),
                            Text('بصوت ${reciter.name}',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: c.text)),
                          ],
                        ),
                      ),
                      IconButton(
                        iconSize: 48,
                        icon:
                            Icon(Icons.play_circle_filled, color: c.gold),
                        onPressed: () => ref
                            .read(playerProvider.notifier)
                            .playQueue(buildQueue(0)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final (i, n) in playlist.surahs.indexed)
                  ListTile(
                    leading: CalligraphyCircle(
                        text: arabicDigits(i + 1), size: 38),
                    title: Text(
                        'سورة ${kSurahs.firstWhere((s) => s.number == n).name}',
                        style: TextStyle(color: c.text)),
                    trailing:
                        Icon(Icons.play_circle_outline, color: c.gold),
                    onTap: () => ref
                        .read(playerProvider.notifier)
                        .playQueue(buildQueue(i)),
                  ),
              ],
            ),
      bottomNavigationBar: const SafeArea(child: MiniPlayer()),
    );
  }
}

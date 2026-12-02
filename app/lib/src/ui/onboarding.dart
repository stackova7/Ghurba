import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../prefs.dart';
import '../services/location_service.dart';
import '../services/prayer.dart';
import '../theme.dart';
import 'shell.dart';
import 'widgets.dart';

/// شاشة الترحيب — ثلاث خطوات عند أول تشغيل.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pager = PageController();
  final TextEditingController _name = TextEditingController();
  int _page = 0;
  bool _locating = false;
  bool _located = false;
  String _locatedName = '';
  String _reciter = 'مشاري';

  static const _reciterChoices = [
    ('مشاري', 'مشاري العفاسي'),
    ('السديس', 'عبدالرحمن السديس'),
    ('المعيقلي', 'ماهر المعيقلي'),
    ('الشريم', 'سعود الشريم'),
    ('ياسر الدوسري', 'ياسر الدوسري'),
    ('سعد الغامدي', 'سعد الغامدي'),
    ('الحصري', 'محمود خليل الحصري'),
    ('المنشاوي', 'محمد صديق المنشاوي'),
  ];

  @override
  void dispose() {
    _pager.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    final result = await useCurrentLocation(ref.read(appPrefsProvider));
    if (!mounted) return;
    setState(() {
      _locating = false;
      _located = result.success;
      _locatedName = result.cityName;
    });
    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error)));
    }
  }

  void _pickCity(BuildContext context) {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            Text('اختر مدينتك',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: c.text)),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final city in kCityPresets)
                    ListTile(
                      leading: Icon(Icons.location_on_outlined,
                          color: c.gold),
                      title: Text(city.name,
                          style: TextStyle(color: c.text)),
                      onTap: () async {
                        final prefs = ref.read(appPrefsProvider);
                        await prefs.setCityName(city.name);
                        await prefs.setCoords(city.lat, city.lng);
                        await prefs.setCalcMethod(city.method);
                        ref
                            .read(prayerSettingsProvider.notifier)
                            .setMethod(city.method);
                        setState(() => _located = true);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _finish() async {
    final prefs = ref.read(appPrefsProvider);
    if (_name.text.trim().isNotEmpty) {
      ref.read(profileProvider.notifier).update(name: _name.text);
    }
    ref.read(favoriteReciterProvider.notifier).set(_reciter);
    await prefs.setOnboarded();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  void _next() {
    if (_page < 2) {
      _pager.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut);
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            Text('غـرباء',
                style: GoogleFonts.amiri(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: c.gold)),
            Text('G h u r b a',
                style: TextStyle(
                    fontSize: 11, letterSpacing: 4, color: c.goldLight)),
            const SizedBox(height: 8),
            Text('رفيقك إلى السكينة',
                style: TextStyle(fontSize: 14, color: c.textDim)),
            Expanded(
              child: PageView(
                controller: _pager,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  // 1) الاسم
                  _Step(
                    emoji: '👋',
                    title: 'أهلاً بك',
                    subtitle: 'ما اسمك الذي نناديك به؟',
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 40),
                      child: TextField(
                        controller: _name,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, color: c.text),
                        decoration: InputDecoration(
                          hintText: 'اسمك الكريم',
                          hintStyle: TextStyle(color: c.textDim),
                          filled: true,
                          fillColor: c.card,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: c.cardBorder),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // 2) الموقع
                  _Step(
                    emoji: '📍',
                    title: 'مواقيت دقيقة لمدينتك',
                    subtitle:
                        'نحتاج موقعك مرة واحدة لحساب أوقات الصلاة والقبلة\n(يبقى على جهازك ولا يُرسل لأحد)',
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _located ? c.green : c.gold,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _locating ? null : _locate,
                      icon: _locating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2))
                          : Icon(
                              _located
                                  ? Icons.check_circle
                                  : Icons.my_location,
                              size: 20,
                              color: const Color(0xFF0A1410)),
                      label: Text(
                          _located
                              ? (_locatedName.isEmpty
                                  ? 'تم تحديد موقعك ✓'
                                  : 'موقعك: $_locatedName ✓')
                              : 'حدد موقعي',
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0A1410))),
                    ),
                    extra: TextButton.icon(
                      onPressed: () => _pickCity(context),
                      icon: Icon(Icons.location_city,
                          size: 18, color: c.goldLight),
                      label: Text('أو اختر مدينتك يدوياً',
                          style: TextStyle(color: c.goldLight)),
                    ),
                  ),
                  // 3) القارئ المفضل
                  _Step(
                    emoji: '🎧',
                    title: 'قارئك المفضل',
                    subtitle: 'سنستخدم صوته عند الاستماع من المصحف',
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final (key, name) in _reciterChoices)
                          InkWell(
                            onTap: () =>
                                setState(() => _reciter = key),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: 82,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _reciter == key
                                    ? c.card
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: _reciter == key
                                        ? c.gold
                                        : c.cardBorder),
                              ),
                              child: Column(
                                children: [
                                  ReciterAvatar(name: name, size: 52),
                                  const SizedBox(height: 6),
                                  Text(name,
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 10.5,
                                          color: _reciter == key
                                              ? c.goldLight
                                              : c.textDim)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // النقاط والأزرار
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: i == _page ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _page ? c.gold : c.cardBorder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  TextButton(
                    onPressed: _finish,
                    child: Text('تخطي',
                        style: TextStyle(color: c.textDim)),
                  ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: c.gold,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 36, vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _next,
                    child: Text(_page == 2 ? 'ابدأ 🌙' : 'التالي',
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A1410))),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? extra;

  const _Step({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.child,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 44)),
          const SizedBox(height: 16),
          Text(title,
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: c.text)),
          const SizedBox(height: 8),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13.5, height: 1.7, color: c.textDim)),
          const SizedBox(height: 28),
          child,
          if (extra != null) ...[const SizedBox(height: 8), extra!],
        ],
      ),
    );
  }
}

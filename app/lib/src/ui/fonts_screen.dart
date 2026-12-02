import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fonts.dart';
import '../prefs.dart';
import '../l10n.dart';
import '../theme.dart';
import 'widgets.dart';

/// شاشة اختيار الخطوط — خط المصحف والأذكار وخط الواجهة، بمعاينة حية.
class FontsScreen extends ConsumerWidget {
  const FontsScreen({super.key});

  TextStyle _preview(String family,
      {required double size, required Color color, double height = 1.8}) {
    final builder = kFontStyles[family];
    if (builder != null) {
      return builder(fontSize: size, color: color, height: height);
    }
    return TextStyle(fontSize: size, color: color, height: height);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final quranFont = ref.watch(quranFontProvider);
    final uiFont = ref.watch(uiFontProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('الخطوط', 'Fonts'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('يُحمَّل الخط عند اختياره لأول مرة (يحتاج اتصالاً) ثم يُحفظ على جهازك',
              style: TextStyle(fontSize: 12, color: c.textDim)),

          const SectionHeader(title: 'خط المصحف والأذكار'),
          for (final font in kQuranFonts)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GhurbaCard(
                padding: const EdgeInsets.all(14),
                onTap: () =>
                    ref.read(quranFontProvider.notifier).set(font.family),
                child: Row(
                  children: [
                    Icon(
                      quranFont == font.family
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      size: 20,
                      color:
                          quranFont == font.family ? c.gold : c.textDim,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(font.label,
                              style: TextStyle(
                                  fontSize: 12, color: c.goldLight)),
                          const SizedBox(height: 6),
                          Text(
                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                            style: _preview(font.family,
                                size: 21, color: c.text),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SectionHeader(title: 'خط الواجهة'),
          for (final font in kUiFonts)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GhurbaCard(
                padding: const EdgeInsets.all(14),
                onTap: () =>
                    ref.read(uiFontProvider.notifier).set(font.family),
                child: Row(
                  children: [
                    Icon(
                      uiFont == font.family
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      size: 20,
                      color: uiFont == font.family ? c.gold : c.textDim,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(font.label,
                              style: TextStyle(
                                  fontSize: 12, color: c.goldLight)),
                          const SizedBox(height: 6),
                          Text(
                            'غرباء — رفيقك إلى السكينة والطمأنينة',
                            style: _preview(font.family,
                                size: 15, color: c.text, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () {
                ref.read(quranFontProvider.notifier).set('Amiri');
                ref
                    .read(uiFontProvider.notifier)
                    .set('IBM Plex Sans Arabic');
              },
              icon: Icon(Icons.restart_alt, size: 18, color: c.textDim),
              label: Text('استعادة الخطوط الافتراضية',
                  style: TextStyle(color: c.textDim)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/asma_allah.dart';
import '../data/surahs.dart';
import '../l10n.dart';
import '../theme.dart';
import 'widgets.dart';

/// شاشة أسماء الله الحسنى — شبكة بطاقات مع معنى موجز.
class AsmaScreen extends StatefulWidget {
  const AsmaScreen({super.key});

  @override
  State<AsmaScreen> createState() => _AsmaScreenState();
}

class _AsmaScreenState extends State<AsmaScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final list = _query.trim().isEmpty
        ? kAsmaAllah
        : kAsmaAllah
            .where((n) =>
                normalizeSimple(n.name).contains(normalizeSimple(_query)) ||
                n.meaning.contains(_query.trim()))
            .toList();

    return Scaffold(
      appBar:
          AppBar(title: Text(tr('أسماء الله الحسنى', '99 Names of Allah'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              '﴿وَلِلَّهِ الْأَسْمَاءُ الْحُسْنَى فَادْعُوهُ بِهَا﴾',
              style: quranStyle(context, size: 18, color: c.goldLight),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(color: c.text),
              decoration: InputDecoration(
                hintText: 'ابحث عن اسم…',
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
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.15,
              ),
              itemCount: list.length,
              itemBuilder: (ctx, i) {
                final item = list[i];
                return GhurbaCard(
                  padding: const EdgeInsets.all(8),
                  onTap: () => _showMeaning(context, item, i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.name,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.amiri(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: c.goldLight,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showMeaning(BuildContext context, AsmaName item, int index) {
    final c = context.gc;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: c.cardBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CalligraphyCircle(text: arabicDigits(index + 1), size: 40),
              const SizedBox(height: 12),
              Text(item.name,
                  style: GoogleFonts.amiri(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: c.gold)),
              const SizedBox(height: 12),
              Text(item.meaning,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 15, height: 1.8, color: c.text)),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('إغلاق', style: TextStyle(color: c.goldLight)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// تطبيع مبسّط للبحث في الأسماء.
String normalizeSimple(String s) => stripTashkeel(s)
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ال', '')
    .trim();

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/surahs.dart';
import '../services/hisn_service.dart';
import '../l10n.dart';
import '../theme.dart';
import 'malath.dart';
import 'widgets.dart';

/// كتاب حصن المسلم كاملاً — 132 باباً مع البحث.
class HisnScreen extends ConsumerStatefulWidget {
  const HisnScreen({super.key});

  @override
  ConsumerState<HisnScreen> createState() => _HisnScreenState();
}

class _HisnScreenState extends ConsumerState<HisnScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final chapters = ref.watch(hisnChaptersProvider);

    return Scaffold(
      appBar:
          AppBar(title: Text(tr('حصن المسلم كاملاً', 'Full Hisn al-Muslim'))),
      body: chapters.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: c.gold)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off, color: c.textDim, size: 44),
              const SizedBox(height: 10),
              Text('يحتاج أول فتح اتصالاً بالإنترنت',
                  style: TextStyle(color: c.text)),
              Text('بعدها يعمل الكتاب كاملاً دون اتصال',
                  style: TextStyle(fontSize: 12, color: c.textDim)),
              TextButton(
                onPressed: () => ref.invalidate(hisnChaptersProvider),
                child: Text('إعادة المحاولة',
                    style: TextStyle(color: c.gold)),
              ),
            ],
          ),
        ),
        data: (all) {
          final list = _query.trim().isEmpty
              ? all
              : all
                  .where((ch) =>
                      stripTashkeel(ch.title).contains(_query.trim()))
                  .toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: TextStyle(color: c.text),
                  decoration: InputDecoration(
                    hintText: 'ابحث في ${arabicDigits(all.length)} باباً…',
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
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: list.length,
                  itemBuilder: (ctx, i) {
                    final chapter = list[i];
                    return ListTile(
                      leading: CalligraphyCircle(
                          text: arabicDigits(i + 1), size: 40),
                      title: Text(chapter.title,
                          style:
                              TextStyle(fontSize: 15, color: c.text)),
                      trailing:
                          Icon(Icons.chevron_left, color: c.textDim),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) =>
                                _HisnChapterLoader(chapter: chapter)),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// يحمّل عناصر الباب ثم يعرضها بشاشة الأذكار المعتادة (عدّاد وصوت ومفضلة).
class _HisnChapterLoader extends ConsumerWidget {
  final HisnChapter chapter;

  const _HisnChapterLoader({required this.chapter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final category = ref.watch(hisnChapterProvider(chapter));
    return category.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(chapter.title)),
        body: Center(child: CircularProgressIndicator(color: c.gold)),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(chapter.title)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('تعذر التحميل — تحقق من الاتصال',
                  style: TextStyle(color: c.text)),
              TextButton(
                onPressed: () =>
                    ref.invalidate(hisnChapterProvider(chapter)),
                child: Text('إعادة المحاولة',
                    style: TextStyle(color: c.gold)),
              ),
            ],
          ),
        ),
      ),
      data: (cat) => ZikrCategoryScreen(category: cat),
    );
  }
}

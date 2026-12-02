import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/books.dart';
import '../data/surahs.dart';
import '../l10n.dart';
import '../prefs.dart';
import '../services/books_service.dart';
import '../services/remote_content.dart';
import '../theme.dart';
import 'widgets.dart';

/// قسم الكتب — تصفح، تحميل، وقراءة كتب PDF داخل التطبيق.
class BooksScreen extends ConsumerStatefulWidget {
  const BooksScreen({super.key});

  @override
  ConsumerState<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends ConsumerState<BooksScreen> {
  String _query = '';
  String _category = 'الكل';

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final downloads = ref.watch(booksProvider);
    // كتب لوحة التحكم تُضاف بعد كتب البداية.
    final remote = ref.watch(remoteBooksProvider).value ?? const <Book>[];
    var books = [...kBooks, ...remote];

    // كل التصنيفات المتاحة = القياسية + أي تصنيف من الكتب.
    final cats = <String>{
      ...kBookCategories,
      for (final b in books) b.category,
    }.toList();

    if (_category != 'الكل') {
      books = books.where((b) => b.category == _category).toList();
    }

    // البحث في العنوان والمؤلف والتصنيف.
    final q = _query.trim();
    if (q.isNotEmpty) {
      books = books
          .where((b) =>
              b.title.contains(q) ||
              b.author.contains(q) ||
              b.category.contains(q))
          .toList();
    }

    // تجميع حسب التصنيف.
    final byCategory = <String, List<Book>>{};
    for (final b in books) {
      byCategory.putIfAbsent(b.category, () => []).add(b);
    }

    return Scaffold(
      appBar: AppBar(title: Text(tr('المكتبة', 'Library'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            style: TextStyle(color: c.text),
            decoration: InputDecoration(
              hintText: 'ابحث عن كتاب أو مؤلف أو تصنيف…',
              hintStyle: TextStyle(color: c.textDim),
              prefixIcon: Icon(Icons.search, color: c.textDim),
              filled: true,
              fillColor: c.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: c.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: c.cardBorder),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // فلتر التصنيفات
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final cat in ['الكل', ...cats])
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _category == cat,
                      selectedColor: c.card,
                      labelStyle: TextStyle(
                          fontSize: 12.5,
                          color: _category == cat
                              ? c.goldLight
                              : c.textDim),
                      side: BorderSide(
                          color: _category == cat ? c.gold : c.cardBorder),
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (books.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(tr('لا نتائج مطابقة', 'No matching results'),
                    style: TextStyle(color: c.textDim)),
              ),
            ),
          for (final entry in byCategory.entries) ...[
            SectionHeader(title: entry.key),
            for (final book in entry.value)
              _BookCard(book: book, state: downloads),
          ],
          const SizedBox(height: 12),
          Center(
            child: Text('تُضاف كتب جديدة عبر التحديثات إن شاء الله',
                style: TextStyle(fontSize: 12, color: c.textDim)),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _BookCard extends ConsumerWidget {
  final Book book;
  final BooksState state;

  const _BookCard({required this.book, required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gc;
    final downloaded = state.isDownloaded(book.id);
    final downloading = state.isDownloading(book.id);
    final progress = state.inProgress[book.id] ?? 0;

    void openReader() {
      final path = ref.read(booksProvider.notifier).localPath(book.id);
      if (path == null) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PdfReaderScreen(book: book, path: path),
      ));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GhurbaCard(
        padding: const EdgeInsets.all(12),
        onTap: downloaded ? openReader : null,
        child: Row(
          children: [
            // غلاف رمزي
            Container(
              width: 54,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [c.card, c.surface],
                ),
                border: Border.all(color: c.gold, width: 1),
              ),
              child: Icon(Icons.menu_book, color: c.goldLight, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title,
                      style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: c.text)),
                  const SizedBox(height: 2),
                  Text(book.author,
                      style: TextStyle(fontSize: 12, color: c.goldLight)),
                  const SizedBox(height: 6),
                  if (downloading)
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 5,
                              backgroundColor: c.surface,
                              color: c.gold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${arabicDigits((progress * 100).round())}٪',
                            style: TextStyle(
                                fontSize: 11, color: c.textDim)),
                      ],
                    )
                  else
                    Text(
                        downloaded
                            ? 'محمّل ✓ · اضغط للقراءة'
                            : '${arabicDigits(book.sizeMb.toStringAsFixed(1))} م.ب',
                        style: TextStyle(
                            fontSize: 11.5,
                            color: downloaded ? c.green : c.textDim)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (downloading)
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (downloaded)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.menu_book, color: c.gold),
                    onPressed: openReader,
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: c.textDim),
                    onPressed: () =>
                        ref.read(booksProvider.notifier).delete(book.id),
                  ),
                ],
              )
            else
              IconButton(
                tooltip: 'تحميل',
                icon: Icon(Icons.download_outlined, color: c.gold),
                onPressed: () => ref
                    .read(booksProvider.notifier)
                    .download(book.id, book.url),
              ),
          ],
        ),
      ),
    );
  }
}

/// عارض PDF — قراءة الكتاب داخل التطبيق مع حفظ آخر صفحة.
class PdfReaderScreen extends ConsumerStatefulWidget {
  final Book book;
  final String path;

  const PdfReaderScreen({super.key, required this.book, required this.path});

  @override
  ConsumerState<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends ConsumerState<PdfReaderScreen> {
  int _page = 0;
  int _total = 0;
  bool _error = false;
  PDFViewController? _controller;

  Future<void> _addBookmark() async {
    final c = context.gc;
    final noteCtrl = TextEditingController();
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text('علامة على صفحة ${arabicDigits(_page + 1)}',
            style: TextStyle(color: c.text, fontSize: 16)),
        content: TextField(
          controller: noteCtrl,
          style: TextStyle(color: c.text),
          decoration: const InputDecoration(
              labelText: 'ملاحظة (اختياري)', hintText: 'مثال: فائدة مهمة'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('إلغاء', style: TextStyle(color: c.textDim))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('حفظ', style: TextStyle(color: c.gold))),
        ],
      ),
    );
    if (save != true) return;
    final prefs = ref.read(appPrefsProvider);
    final marks = prefs.bookmarks(widget.book.id);
    marks.add('$_page|${noteCtrl.text.trim()}');
    await prefs.setBookmarks(widget.book.id, marks);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('أُضيفت العلامة ✓')));
    }
  }

  void _showBookmarks() {
    final c = context.gc;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final prefs = ref.read(appPrefsProvider);
          final marks = prefs.bookmarks(widget.book.id);
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 14),
                Text('العلامات المرجعية',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: c.text)),
                if (marks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('لا علامات بعد — اضغط 🔖 لإضافة علامة',
                        style: TextStyle(color: c.textDim)),
                  ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (var i = 0; i < marks.length; i++)
                        Builder(builder: (_) {
                          final parts = marks[i].split('|');
                          final page = int.tryParse(parts.first) ?? 0;
                          final note =
                              parts.length > 1 ? parts.sublist(1).join('|') : '';
                          return ListTile(
                            leading: Icon(Icons.bookmark, color: c.gold),
                            title: Text('صفحة ${arabicDigits(page + 1)}',
                                style: TextStyle(color: c.text)),
                            subtitle: note.isEmpty
                                ? null
                                : Text(note,
                                    style: TextStyle(
                                        fontSize: 12, color: c.textDim)),
                            trailing: IconButton(
                              icon: Icon(Icons.delete_outline,
                                  color: c.textDim, size: 20),
                              onPressed: () async {
                                marks.removeAt(i);
                                await prefs.setBookmarks(
                                    widget.book.id, marks);
                                setSheet(() {});
                              },
                            ),
                            onTap: () {
                              _controller?.setPage(page);
                              Navigator.pop(ctx);
                            },
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final prefs = ref.read(appPrefsProvider);
    final startPage = prefs.bookPage(widget.book.id);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(widget.book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.amiri(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: c.gold)),
            if (_total > 0)
              Text('صفحة ${arabicDigits(_page + 1)} من ${arabicDigits(_total)}',
                  style: TextStyle(fontSize: 11, color: c.textDim)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'إضافة علامة على هذه الصفحة',
            icon: Icon(Icons.bookmark_add_outlined, color: c.gold),
            onPressed: _addBookmark,
          ),
          IconButton(
            tooltip: 'العلامات المرجعية',
            icon: Icon(Icons.bookmarks_outlined, color: c.gold),
            onPressed: _showBookmarks,
          ),
        ],
      ),
      body: _error
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('تعذّر فتح الكتاب — قد يكون الملف تالفاً، احذفه وأعد تحميله',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.text)),
              ),
            )
          : PDFView(
              filePath: widget.path,
              defaultPage: startPage,
              enableSwipe: true,
              swipeHorizontal: true,
              autoSpacing: true,
              pageFling: true,
              onViewCreated: (ctrl) => _controller = ctrl,
              onRender: (pages) => setState(() => _total = pages ?? 0),
              onError: (_) => setState(() => _error = true),
              onPageChanged: (page, total) {
                setState(() {
                  _page = page ?? 0;
                  _total = total ?? 0;
                });
                prefs.setBookPage(widget.book.id, page ?? 0);
              },
            ),
    );
  }
}

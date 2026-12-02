/// كتب PDF — كتالوج البداية بكتب سنية مشهورة موثوقة (روابط archive.org الدائمة).
/// يُوسَّع من لوحة التحكم لاحقاً (remote_content). كل رابط مُتحقق أنه يخدم PDF.
class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String url;
  final double sizeMb;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.url,
    required this.sizeMb,
  });
}

/// التصنيفات القياسية للمكتبة — تظهر كأقسام وتمتلئ من لوحة التحكم.
const List<String> kBookCategories = [
  'العقيدة',
  'التفسير',
  'الحديث',
  'الفقه',
  'السيرة',
  'الرقائق',
];

const List<Book> kBooks = [
  Book(
    id: 'riyad_salihin',
    title: 'صحيح رياض الصالحين',
    author: 'الإمام النووي — تحقيق الألباني',
    category: 'الحديث',
    sizeMb: 14.3,
    url:
        'https://archive.org/download/alfirdwsiy2018_gmail_2763/2763%20-%20%D8%B5%D8%AD%D9%8A%D8%AD%20%D8%B1%D9%8A%D8%A7%D8%B6%20%D8%A7%D9%84%D8%B5%D8%A7%D9%84%D8%AD%D9%8A%D9%86%20%20%20%D9%83%D8%AA%D8%A7%D8%A8%20%20%D8%A7%D9%82%D8%B1%D8%A7%20%20%D8%A7%D9%88%D9%86%D9%84%D8%A7%D9%8A%D9%86.pdf',
  ),
  Book(
    id: 'bulugh_maram',
    title: 'بلوغ المرام من أدلة الأحكام',
    author: 'الحافظ ابن حجر العسقلاني',
    category: 'الحديث',
    sizeMb: 7.5,
    url:
        'https://archive.org/download/alfirdwsiy2018_gmail_1777/1777%20-%20%D8%A8%D9%84%D9%88%D8%BA%20%D8%A7%D9%84%D9%85%D8%B1%D8%A7%D9%85%20%20%D8%A8%D8%AF%D9%88%D9%86%20%D8%AD%D8%A7%D8%B4%D9%8A%D8%A9%20%D8%A3%D9%88%20%D8%A5%D8%AD%D8%A7%D9%84%D8%A7%D8%AA%20%D9%85%D8%B9%20%D9%81%D9%87%D8%B1%D8%B3%D8%A9%20%D9%85%D9%81%D8%B5%D9%84%D8%A9%20%20%D9%83%D8%AA%D8%A7%D8%A8%20%D8%A7%D9%82%D8%B1%D8%A7%20%20%D8%A7%D9%88%D9%86%D9%84%D8%A7%D9%8A%D9%86%20%20%20.pdf',
  ),
  Book(
    id: 'sharh_wasitiyyah',
    title: 'شرح العقيدة الواسطية',
    author: 'ابن تيمية — شرح ابن عثيمين',
    category: 'العقيدة',
    sizeMb: 19.4,
    url:
        'https://archive.org/download/29956Pdf/2995%20-%20%D8%B4%D8%B1%D8%AD%20%D8%A7%D9%84%D9%88%D8%A7%D8%B3%D8%B7%D9%8A%D8%A9%20-%20%D8%B4%D8%B1%D8%AD%20(%D8%A7%D9%84%D8%B9%D9%82%D9%8A%D8%AF%D8%A9%20%D8%A7%D9%84%D9%88%D8%A7%D8%B3%D8%B7%D9%8A%D8%A9)%20%D9%84%D8%A7%D8%A8%D9%86%20%D8%AA%D9%8A%D9%85%D9%8A%D8%A9%20-%20%D9%85%D8%AD%D9%85%D8%AF%20%D8%B5%D8%A7%D9%84%D8%AD%20%D8%A7%D8%A8%D9%86%20%D8%B9%D8%AB%D9%8A%D9%85%D9%8A%D9%86%20(%D8%AA)%20%D8%B3%D8%B9%D8%AF%20%D8%A7%D9%84%D8%B5%D9%85%D9%8A%D9%84%20(%D8%B76)%20%D8%AF%D8%A7%D8%B1%20%D8%A7%D8%A8%D9%86%20%D8%A7%D9%84%D8%AC%D9%88%D8%B2%D9%8A%20%20%D9%83%D8%AA%D8%A7%D8%A8%20%D8%A7%D9%82%D8%B1%D8%A7%20%D8%A7%D9%88%D9%86%D9%84%D8%A7%D9%8A%D9%86%20%20%20%20%20pdf%20%20%20.pdf',
  ),
];

/// المؤذنون المتاحون — كل واحد له:
/// - صوت قصير (42ث) في res/raw/adhan_{key}.mp3 لصوت الإشعار
/// - أذان كامل في assets/audio/adhan_{key}_full.mp3 للتشغيل عند اللمس والتجربة
/// المصدر: cdn.aladhan.com (متاح مجاناً)، وكلهم من أهل السنة.
class Muezzin {
  final String key;
  final String name;
  final String origin;

  const Muezzin(this.key, this.name, this.origin);

  /// اسم مورد الصوت القصير في أندرويد (res/raw).
  String get rawSound => 'adhan_$key';

  /// مسار الأذان الكامل كأصل Flutter.
  String get fullAsset => 'assets/audio/adhan_${key}_full.mp3';

  /// معرّف قناة الإشعار (نسخة v3 لكل مؤذن — القنوات لا تتغير بعد إنشائها).
  String get channelId => 'adhan_${key}_v3';
}

const List<Muezzin> kMuezzins = [
  Muezzin('makki', 'أذان الحرم المكي', 'مكة المكرمة 🕋'),
  Muezzin('madani', 'أذان الحرم المدني', 'المدينة المنورة'),
  Muezzin('afasy', 'مشاري راشد العفاسي', 'الكويت'),
  Muezzin('nafees', 'أحمد النفيس', 'البحرين'),
  Muezzin('zahrani', 'منصور الزهراني', 'السعودية'),
  Muezzin('ozcan', 'مصطفى أوزجان', 'تركيا'),
];

Muezzin muezzinByKey(String key) =>
    kMuezzins.firstWhere((m) => m.key == key, orElse: () => kMuezzins.first);

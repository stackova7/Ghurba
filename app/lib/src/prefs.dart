import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/surahs.dart';

/// غلاف التخزين المحلي — كل إعدادات وبيانات المستخدم.
class AppPrefs {
  final SharedPreferences _p;
  AppPrefs(this._p);

  static Future<AppPrefs> load() async =>
      AppPrefs(await SharedPreferences.getInstance());

  // الملف الشخصي
  String get userName => _p.getString('userName') ?? 'أحمد';
  Future<void> setUserName(String v) => _p.setString('userName', v);
  String get userTagline => _p.getString('userTagline') ?? 'باحث عن السكينة';
  Future<void> setUserTagline(String v) => _p.setString('userTagline', v);

  // المظهر
  bool get darkMode => _p.getBool('darkMode') ?? true;
  Future<void> setDarkMode(bool v) => _p.setBool('darkMode', v);

  // ثيم الألوان
  String get themeId => _p.getString('themeId') ?? 'emerald';
  Future<void> setThemeId(String v) => _p.setString('themeId', v);

  // لون التمييز المخصص (ARGB) — null/غياب المفتاح يعني ذهبي الثيم الأصلي
  int? get accentColor {
    final v = _p.getInt('accentColor') ?? 0;
    return v == 0 ? null : v;
  }

  Future<void> setAccentColor(int? v) async {
    if (v == null) {
      await _p.remove('accentColor');
    } else {
      await _p.setInt('accentColor', v);
    }
  }

  // إعدادات المواقيت
  String get calcMethod => _p.getString('calcMethod') ?? 'umm_al_qura';
  Future<void> setCalcMethod(String v) => _p.setString('calcMethod', v);
  String get madhab => _p.getString('madhab') ?? 'shafi';
  Future<void> setMadhab(String v) => _p.setString('madhab', v);

  /// تعديل يدوي (± دقائق) لوقت صلاة معيّنة (fajr/sunrise/dhuhr/asr/maghrib/isha).
  int prayerAdjustment(String key) => _p.getInt('adj_$key') ?? 0;
  Future<void> setPrayerAdjustment(String key, int minutes) =>
      _p.setInt('adj_$key', minutes);
  Map<String, int> get prayerAdjustments => {
        for (final k in ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'])
          k: _p.getInt('adj_$k') ?? 0,
      };

  /// قاعدة خطوط العرض العالية (auto/middle_of_night/seventh_of_night/twilight_angle).
  String get highLatRule => _p.getString('highLatRule') ?? 'auto';
  Future<void> setHighLatRule(String v) => _p.setString('highLatRule', v);
  double? get lat => _p.getDouble('lat');
  double? get lng => _p.getDouble('lng');
  Future<void> setCoords(double lat, double lng) async {
    await _p.setDouble('lat', lat);
    await _p.setDouble('lng', lng);
  }

  /// اسم المدينة المختارة يدوياً (فارغ = تحديد تلقائي بالموقع).
  String get cityName => _p.getString('cityName') ?? '';
  Future<void> setCityName(String v) => _p.setString('cityName', v);

  /// اسم الموقع المكتشف تلقائياً (للعرض فقط في وضع GPS).
  String get detectedCity => _p.getString('detectedCity') ?? '';
  Future<void> setDetectedCity(String v) => _p.setString('detectedCity', v);

  /// آخر صفحة مقروءة في كتاب PDF.
  int bookPage(String id) => _p.getInt('book_page_$id') ?? 0;
  Future<void> setBookPage(String id, int page) =>
      _p.setInt('book_page_$id', page);

  /// العلامات المرجعية لكتاب — كل عنصر "الصفحة|الملاحظة".
  List<String> bookmarks(String id) =>
      _p.getStringList('book_marks_$id') ?? [];
  Future<void> setBookmarks(String id, List<String> marks) =>
      _p.setStringList('book_marks_$id', marks);

  // آخر قراءة
  int get lastSurah => _p.getInt('lastSurah') ?? 18;
  int get lastAyah => _p.getInt('lastAyah') ?? 1;
  Future<void> setLastRead(int surah, int ayah) async {
    await _p.setInt('lastSurah', surah);
    await _p.setInt('lastAyah', ayah);
  }

  // آخر صفحة في المصحف
  int get lastMushafPage => _p.getInt('lastMushafPage') ?? 1;
  Future<void> setLastMushafPage(int v) => _p.setInt('lastMushafPage', v);

  // صوت الأذان الكامل في الإشعار
  bool get adhanSoundOn => _p.getBool('adhanSoundOn') ?? true;
  Future<void> setAdhanSoundOn(bool v) => _p.setBool('adhanSoundOn', v);

  // المؤذن المختار (مفتاح من kMuezzins)
  String get muezzin => _p.getString('muezzin') ?? 'afasy';
  Future<void> setMuezzin(String v) => _p.setString('muezzin', v);

  // تذكير أذكار الصباح والمساء
  bool get adhkarRemindersOn => _p.getBool('adhkarRemindersOn') ?? true;
  Future<void> setAdhkarRemindersOn(bool v) =>
      _p.setBool('adhkarRemindersOn', v);

  // تنبيه قبل الصلاة بربع ساعة
  bool get prePrayerOn => _p.getBool('prePrayerOn') ?? true;
  Future<void> setPrePrayerOn(bool v) => _p.setBool('prePrayerOn', v);

  // تذكير صيام السنن (الاثنين والخميس والأيام البيض...)
  bool get fastingRemindersOn => _p.getBool('fastingRemindersOn') ?? true;
  Future<void> setFastingRemindersOn(bool v) =>
      _p.setBool('fastingRemindersOn', v);

  // شاشة الترحيب
  bool get onboarded => _p.getBool('onboarded') ?? false;
  Future<void> setOnboarded() => _p.setBool('onboarded', true);

  // القارئ المفضل (جزء من الاسم للمطابقة)
  String get favoriteReciter => _p.getString('favoriteReciter') ?? 'مشاري';
  Future<void> setFavoriteReciter(String v) =>
      _p.setString('favoriteReciter', v);

  // لغة الواجهة
  String get appLanguage => _p.getString('appLanguage') ?? 'ar';
  Future<void> setAppLanguage(String v) => _p.setString('appLanguage', v);

  // الخطوط
  String get quranFont => _p.getString('quranFont') ?? 'Amiri';
  Future<void> setQuranFont(String v) => _p.setString('quranFont', v);
  String get uiFont => _p.getString('uiFont') ?? 'IBM Plex Sans Arabic';
  Future<void> setUiFont(String v) => _p.setString('uiFont', v);

  // خطة الختمة: عدد الأيام، تاريخ البدء، صفحة البدء
  int? get khatmahDays {
    final d = _p.getInt('khatmahDays') ?? 0;
    return d > 0 ? d : null;
  }

  DateTime? get khatmahStart {
    final s = _p.getString('khatmahStart');
    return s == null ? null : DateTime.tryParse(s);
  }

  int get khatmahStartPage => _p.getInt('khatmahStartPage') ?? 1;

  Future<void> startKhatmah(int days, int fromPage) async {
    final today = DateTime.now();
    await _p.setInt('khatmahDays', days);
    await _p.setString('khatmahStart',
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}');
    await _p.setInt('khatmahStartPage', fromPage);
    await _p.setBool('khatmahCounted', false);
  }

  Future<void> cancelKhatmah() => _p.setInt('khatmahDays', 0);

  /// لضمان احتساب الختمة مرة واحدة عند إتمامها.
  bool get khatmahCounted => _p.getBool('khatmahCounted') ?? false;
  Future<void> markKhatmahCounted() => _p.setBool('khatmahCounted', true);

  // المفضلة (أذكار)
  List<String> get favoriteAdhkar => _p.getStringList('favAdhkar') ?? [];
  Future<void> setFavoriteAdhkar(List<String> v) =>
      _p.setStringList('favAdhkar', v);

  // التلاوات المفضلة — كل عنصر "moshafId|surah|reciterName|surahName"
  List<String> get favoriteRecitations =>
      _p.getStringList('favRecitations') ?? [];
  Future<void> setFavoriteRecitations(List<String> v) =>
      _p.setStringList('favRecitations', v);

  // الإحصائيات
  int get streak => _p.getInt('streak') ?? 1;
  int get listenSessions => _p.getInt('listenSessions') ?? 0;
  Future<void> incrementListenSessions() =>
      _p.setInt('listenSessions', listenSessions + 1);

  // إحصائيات روحية
  int get khatmahsCompleted => _p.getInt('khatmahsCompleted') ?? 0;
  Future<void> incrementKhatmahs() =>
      _p.setInt('khatmahsCompleted', khatmahsCompleted + 1);

  int get longestStreak => _p.getInt('longestStreak') ?? 0;
  int get tasbihTotal => _p.getInt('tasbihTotal') ?? 0;
  Future<void> addTasbih(int n) =>
      _p.setInt('tasbihTotal', tasbihTotal + n);

  /// تُستدعى عند فتح التطبيق لتحديث سلسلة الأيام المتتابعة.
  Future<void> touchStreak() async {
    final today = DateTime.now();
    final todayKey =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final last = _p.getString('lastOpenDay');
    if (last == todayKey) return;
    final yesterday = today.subtract(const Duration(days: 1));
    final yKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    await _p.setInt('streak', last == yKey ? streak + 1 : 1);
    await _p.setString('lastOpenDay', todayKey);
    // أطول سلسلة
    if (streak > longestStreak) {
      await _p.setInt('longestStreak', streak);
    }
  }

  // مفاتيح إشعارات (واجهة فقط في هذه النسخة)
  bool get notificationsOn => _p.getBool('notificationsOn') ?? true;
  Future<void> setNotificationsOn(bool v) => _p.setBool('notificationsOn', v);
  bool get prayerAlertsOn => _p.getBool('prayerAlertsOn') ?? true;
  Future<void> setPrayerAlertsOn(bool v) => _p.setBool('prayerAlertsOn', v);

  Future<void> resetAll() => _p.clear();

  // ---------- النسخ الاحتياطي ----------

  static const _backupKeys = [
    'userName', 'userTagline', 'darkMode', 'themeId', 'accentColor', //
    'calcMethod', 'madhab', 'lat', 'lng', 'highLatRule',
    'adj_fajr', 'adj_sunrise', 'adj_dhuhr', 'adj_asr', 'adj_maghrib', 'adj_isha',
    'lastSurah', 'lastAyah', 'lastMushafPage',
    'favAdhkar', 'streak', 'listenSessions', 'lastOpenDay',
    'notificationsOn', 'prayerAlertsOn', 'adhanSoundOn',
    'adhkarRemindersOn', 'prePrayerOn', 'fastingRemindersOn',
    'khatmahDays', 'khatmahStart', 'khatmahStartPage',
    'favoriteReciter', 'quranFont', 'uiFont', 'onboarded',
  ];

  /// تصدير كل بيانات المستخدم كخريطة JSON.
  Map<String, dynamic> exportData() {
    final data = <String, dynamic>{};
    for (final key in _backupKeys) {
      final value = _p.get(key);
      if (value != null) data[key] = value;
    }
    return {'app': 'ghurba', 'version': 1, 'data': data};
  }

  /// استيراد نسخة احتياطية — يعيد عدد المفاتيح المستوردة.
  Future<int> importData(Map<String, dynamic> backup) async {
    final data = backup['data'];
    if (backup['app'] != 'ghurba' || data is! Map) return 0;
    var count = 0;
    for (final key in _backupKeys) {
      final value = data[key];
      if (value == null) continue;
      if (value is bool) {
        await _p.setBool(key, value);
      } else if (value is int) {
        await _p.setInt(key, value);
      } else if (value is double) {
        await _p.setDouble(key, value);
      } else if (value is String) {
        await _p.setString(key, value);
      } else if (value is List) {
        await _p.setStringList(key, value.map((e) => e.toString()).toList());
      } else {
        continue;
      }
      count++;
    }
    return count;
  }
}

/// يُحقن في main() بعد التحميل.
final appPrefsProvider =
    Provider<AppPrefs>((ref) => throw UnimplementedError());

class DarkModeNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(appPrefsProvider).darkMode;
  void set(bool v) {
    state = v;
    ref.read(appPrefsProvider).setDarkMode(v);
  }
}

final darkModeProvider =
    NotifierProvider<DarkModeNotifier, bool>(DarkModeNotifier.new);

class ThemeIdNotifier extends Notifier<String> {
  @override
  String build() => ref.read(appPrefsProvider).themeId;
  void set(String v) {
    state = v;
    ref.read(appPrefsProvider).setThemeId(v);
  }
}

final themeIdProvider =
    NotifierProvider<ThemeIdNotifier, String>(ThemeIdNotifier.new);

class AccentColorNotifier extends Notifier<int?> {
  @override
  int? build() => ref.read(appPrefsProvider).accentColor;
  void set(int? v) {
    state = v;
    ref.read(appPrefsProvider).setAccentColor(v);
  }
}

final accentColorProvider =
    NotifierProvider<AccentColorNotifier, int?>(AccentColorNotifier.new);

class PrayerAlertsNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(appPrefsProvider).prayerAlertsOn;
  void set(bool v) {
    state = v;
    ref.read(appPrefsProvider).setPrayerAlertsOn(v);
  }
}

final prayerAlertsProvider =
    NotifierProvider<PrayerAlertsNotifier, bool>(PrayerAlertsNotifier.new);

class PrePrayerNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(appPrefsProvider).prePrayerOn;
  void set(bool v) {
    state = v;
    ref.read(appPrefsProvider).setPrePrayerOn(v);
  }
}

final prePrayerProvider =
    NotifierProvider<PrePrayerNotifier, bool>(PrePrayerNotifier.new);

class FastingRemindersNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(appPrefsProvider).fastingRemindersOn;
  void set(bool v) {
    state = v;
    ref.read(appPrefsProvider).setFastingRemindersOn(v);
  }
}

final fastingRemindersProvider =
    NotifierProvider<FastingRemindersNotifier, bool>(
        FastingRemindersNotifier.new);

class LanguageNotifier extends Notifier<String> {
  @override
  String build() => ref.read(appPrefsProvider).appLanguage;
  void set(String v) {
    state = v;
    ref.read(appPrefsProvider).setAppLanguage(v);
  }
}

final languageProvider =
    NotifierProvider<LanguageNotifier, String>(LanguageNotifier.new);

class QuranFontNotifier extends Notifier<String> {
  @override
  String build() => ref.read(appPrefsProvider).quranFont;
  void set(String v) {
    state = v;
    ref.read(appPrefsProvider).setQuranFont(v);
  }
}

final quranFontProvider =
    NotifierProvider<QuranFontNotifier, String>(QuranFontNotifier.new);

class UiFontNotifier extends Notifier<String> {
  @override
  String build() => ref.read(appPrefsProvider).uiFont;
  void set(String v) {
    state = v;
    ref.read(appPrefsProvider).setUiFont(v);
  }
}

final uiFontProvider =
    NotifierProvider<UiFontNotifier, String>(UiFontNotifier.new);

class FavoriteReciterNotifier extends Notifier<String> {
  @override
  String build() => ref.read(appPrefsProvider).favoriteReciter;
  void set(String v) {
    state = v;
    ref.read(appPrefsProvider).setFavoriteReciter(v);
  }
}

final favoriteReciterProvider =
    NotifierProvider<FavoriteReciterNotifier, String>(
        FavoriteReciterNotifier.new);

/// موضع القراءة في المصحف (بالصفحات) — أساس حساب ورد الختمة.
class MushafPageNotifier extends Notifier<int> {
  @override
  int build() => ref.read(appPrefsProvider).lastMushafPage;
  void set(int page) {
    state = page;
    ref.read(appPrefsProvider).setLastMushafPage(page);
  }
}

final mushafPageProvider =
    NotifierProvider<MushafPageNotifier, int>(MushafPageNotifier.new);

class AdhkarRemindersNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(appPrefsProvider).adhkarRemindersOn;
  void set(bool v) {
    state = v;
    ref.read(appPrefsProvider).setAdhkarRemindersOn(v);
  }
}

final adhkarRemindersProvider =
    NotifierProvider<AdhkarRemindersNotifier, bool>(
        AdhkarRemindersNotifier.new);

class AdhanSoundNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(appPrefsProvider).adhanSoundOn;
  void set(bool v) {
    state = v;
    ref.read(appPrefsProvider).setAdhanSoundOn(v);
  }
}

final adhanSoundProvider =
    NotifierProvider<AdhanSoundNotifier, bool>(AdhanSoundNotifier.new);

class MuezzinNotifier extends Notifier<String> {
  @override
  String build() => ref.read(appPrefsProvider).muezzin;
  void set(String v) {
    state = v;
    ref.read(appPrefsProvider).setMuezzin(v);
  }
}

final muezzinProvider =
    NotifierProvider<MuezzinNotifier, String>(MuezzinNotifier.new);

class NotificationsNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(appPrefsProvider).notificationsOn;
  void set(bool v) {
    state = v;
    ref.read(appPrefsProvider).setNotificationsOn(v);
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, bool>(NotificationsNotifier.new);

class ProfileState {
  final String name;
  final String tagline;
  const ProfileState(this.name, this.tagline);
}

class ProfileNotifier extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    final p = ref.read(appPrefsProvider);
    return ProfileState(p.userName, p.userTagline);
  }

  void update({String? name, String? tagline}) {
    final p = ref.read(appPrefsProvider);
    if (name != null && name.trim().isNotEmpty) {
      p.setUserName(name.trim());
    }
    if (tagline != null && tagline.trim().isNotEmpty) {
      p.setUserTagline(tagline.trim());
    }
    state = ProfileState(p.userName, p.userTagline);
  }
}

final profileProvider =
    NotifierProvider<ProfileNotifier, ProfileState>(ProfileNotifier.new);

class LastReadState {
  final int surah;
  final int ayah;
  const LastReadState(this.surah, this.ayah);
}

class LastReadNotifier extends Notifier<LastReadState> {
  @override
  LastReadState build() {
    final p = ref.read(appPrefsProvider);
    return LastReadState(p.lastSurah, p.lastAyah);
  }

  void set(int surah, int ayah) {
    ref.read(appPrefsProvider).setLastRead(surah, ayah);
    state = LastReadState(surah, ayah);
    // مزامنة موضع المصحف (تقديراً) ليتقدم ورد الختمة من القارئ النصي أيضاً.
    final page = pageOfAyah(surah, ayah);
    final notifier = ref.read(mushafPageProvider.notifier);
    if (page > ref.read(mushafPageProvider)) notifier.set(page);
  }
}

final lastReadProvider =
    NotifierProvider<LastReadNotifier, LastReadState>(LastReadNotifier.new);

class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() =>
      ref.read(appPrefsProvider).favoriteAdhkar.toSet();

  void toggle(String id) {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    state = next;
    ref.read(appPrefsProvider).setFavoriteAdhkar(next.toList());
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);

/// تلاوة مفضلة محفوظة.
class FavRecitation {
  final int moshafId;
  final int surah;
  final String reciter;
  final String surahName;

  const FavRecitation(
      this.moshafId, this.surah, this.reciter, this.surahName);

  String get key => '$moshafId|$surah';
  String encode() => '$moshafId|$surah|$reciter|$surahName';

  static FavRecitation? decode(String s) {
    final p = s.split('|');
    if (p.length < 4) return null;
    final m = int.tryParse(p[0]);
    final su = int.tryParse(p[1]);
    if (m == null || su == null) return null;
    return FavRecitation(m, su, p[2], p[3]);
  }
}

class FavRecitationsNotifier extends Notifier<List<FavRecitation>> {
  @override
  List<FavRecitation> build() => ref
      .read(appPrefsProvider)
      .favoriteRecitations
      .map(FavRecitation.decode)
      .whereType<FavRecitation>()
      .toList();

  bool contains(int moshafId, int surah) =>
      state.any((r) => r.moshafId == moshafId && r.surah == surah);

  void toggle(FavRecitation rec) {
    final next = [...state];
    final i =
        next.indexWhere((r) => r.moshafId == rec.moshafId && r.surah == rec.surah);
    if (i >= 0) {
      next.removeAt(i);
    } else {
      next.insert(0, rec);
    }
    state = next;
    ref
        .read(appPrefsProvider)
        .setFavoriteRecitations(next.map((r) => r.encode()).toList());
  }
}

final favRecitationsProvider =
    NotifierProvider<FavRecitationsNotifier, List<FavRecitation>>(
        FavRecitationsNotifier.new);

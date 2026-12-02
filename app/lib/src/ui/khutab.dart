import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/surahs.dart';
import '../theme.dart';
import 'widgets.dart';

/// قسم الخطب والمحتوى — نصوص تراثية موثوقة مضمّنة (دون اتصال).
class Khutba {
  final String title;
  final String speaker;
  final String occasion;
  final String text;
  final String source;
  final String tag;
  final int readMinutes;
  final String thumb;

  const Khutba({
    required this.title,
    required this.speaker,
    required this.occasion,
    required this.text,
    required this.source,
    required this.tag,
    required this.readMinutes,
    required this.thumb,
  });
}

const List<Khutba> kKhutab = [
  Khutba(
    title: 'خطبة حجة الوداع',
    speaker: 'رسول الله ﷺ',
    occasion: 'يوم عرفة، السنة العاشرة للهجرة',
    source: 'رواه مسلم في صحيحه بنحوه',
    tag: 'إيمانيات',
    readMinutes: 4,
    thumb: 'assets/art/khutba_lantern.png',
    text: '''الحمد لله، نحمده ونستعينه ونستغفره، ونعوذ بالله من شرور أنفسنا ومن سيئات أعمالنا.

«أيها الناس، اسمعوا قولي، فإني لا أدري لعلي لا ألقاكم بعد عامي هذا بهذا الموقف أبداً.

أيها الناس، إن دماءكم وأموالكم عليكم حرام، كحرمة يومكم هذا، في شهركم هذا، في بلدكم هذا، ألا كل شيء من أمر الجاهلية تحت قدمي موضوع.

فاتقوا الله في النساء، فإنكم أخذتموهن بأمان الله، واستحللتم فروجهن بكلمة الله، ولهن عليكم رزقهن وكسوتهن بالمعروف.

وقد تركت فيكم ما لن تضلوا بعده إن اعتصمتم به: كتاب الله.

وأنتم تُسألون عني، فما أنتم قائلون؟» قالوا: نشهد أنك قد بلّغت وأدّيت ونصحت. فقال بإصبعه السبابة يرفعها إلى السماء وينكتها إلى الناس: «اللهم اشهد، اللهم اشهد» ثلاث مرات.''',
  ),
  Khutba(
    title: 'خطبة الحاجة',
    speaker: 'رسول الله ﷺ',
    occasion: 'كان النبي ﷺ يفتتح بها خطبه ودروسه',
    source: 'رواها أهل السنن، وصححها الألباني',
    tag: 'القرآن الكريم',
    readMinutes: 3,
    thumb: 'assets/art/thumb_khutba1.png',
    text: '''«إن الحمد لله، نحمده ونستعينه ونستغفره، ونعوذ بالله من شرور أنفسنا ومن سيئات أعمالنا، من يهده الله فلا مضل له، ومن يضلل فلا هادي له، وأشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمداً عبده ورسوله.

﴿يَا أَيُّهَا الَّذِينَ آمَنُوا اتَّقُوا اللَّهَ حَقَّ تُقَاتِهِ وَلَا تَمُوتُنَّ إِلَّا وَأَنْتُمْ مُسْلِمُونَ﴾

﴿يَا أَيُّهَا النَّاسُ اتَّقُوا رَبَّكُمُ الَّذِي خَلَقَكُمْ مِنْ نَفْسٍ وَاحِدَةٍ وَخَلَقَ مِنْهَا زَوْجَهَا وَبَثَّ مِنْهُمَا رِجَالًا كَثِيرًا وَنِسَاءً وَاتَّقُوا اللَّهَ الَّذِي تَسَاءَلُونَ بِهِ وَالْأَرْحَامَ إِنَّ اللَّهَ كَانَ عَلَيْكُمْ رَقِيبًا﴾

﴿يَا أَيُّهَا الَّذِينَ آمَنُوا اتَّقُوا اللَّهَ وَقُولُوا قَوْلًا سَدِيدًا * يُصْلِحْ لَكُمْ أَعْمَالَكُمْ وَيَغْفِرْ لَكُمْ ذُنُوبَكُمْ وَمَنْ يُطِعِ اللَّهَ وَرَسُولَهُ فَقَدْ فَازَ فَوْزًا عَظِيمًا﴾

أما بعد: فإن أصدق الحديث كتاب الله، وأحسن الهدي هدي محمد ﷺ، وشر الأمور محدثاتها، وكل محدثة بدعة، وكل بدعة ضلالة».''',
  ),
  Khutba(
    title: 'خطبة أبي بكر الصديق عند البيعة',
    speaker: 'أبو بكر الصديق رضي الله عنه',
    occasion: 'بعد مبايعته بالخلافة',
    source: 'من مشهور خطب الصحابة، رواها ابن إسحاق',
    tag: 'إيمانيات',
    readMinutes: 2,
    thumb: 'assets/art/thumb_khutba2.png',
    text: '''حمد الله وأثنى عليه ثم قال:

«أما بعد، أيها الناس، فإني قد وُلّيت عليكم ولست بخيركم، فإن أحسنتُ فأعينوني، وإن أسأتُ فقوّموني.

الصدقُ أمانة، والكذبُ خيانة.

والضعيف فيكم قويٌّ عندي حتى أُرجع عليه حقه إن شاء الله، والقوي فيكم ضعيفٌ عندي حتى آخذ الحق منه إن شاء الله.

لا يدَعُ قومٌ الجهادَ في سبيل الله إلا ضربهم الله بالذل، ولا تشيعُ الفاحشةُ في قوم قط إلا عمّهم الله بالبلاء.

أطيعوني ما أطعتُ الله ورسوله، فإذا عصيتُ الله ورسوله فلا طاعة لي عليكم.

قوموا إلى صلاتكم يرحمكم الله».''',
  ),
  Khutba(
    title: 'وصايا لقمان الحكيم لابنه',
    speaker: 'لقمان الحكيم',
    occasion: 'كما وردت في القرآن الكريم',
    source: 'سورة لقمان 13-19',
    tag: 'تزكية النفس',
    readMinutes: 2,
    thumb: 'assets/art/thumb_khutba3.png',
    text: '''﴿وَإِذْ قَالَ لُقْمَانُ لِابْنِهِ وَهُوَ يَعِظُهُ يَا بُنَيَّ لَا تُشْرِكْ بِاللَّهِ إِنَّ الشِّرْكَ لَظُلْمٌ عَظِيمٌ﴾

﴿يَا بُنَيَّ إِنَّهَا إِنْ تَكُ مِثْقَالَ حَبَّةٍ مِنْ خَرْدَلٍ فَتَكُنْ فِي صَخْرَةٍ أَوْ فِي السَّمَاوَاتِ أَوْ فِي الْأَرْضِ يَأْتِ بِهَا اللَّهُ إِنَّ اللَّهَ لَطِيفٌ خَبِيرٌ﴾

﴿يَا بُنَيَّ أَقِمِ الصَّلَاةَ وَأْمُرْ بِالْمَعْرُوفِ وَانْهَ عَنِ الْمُنْكَرِ وَاصْبِرْ عَلَى مَا أَصَابَكَ إِنَّ ذَلِكَ مِنْ عَزْمِ الْأُمُورِ﴾

﴿وَلَا تُصَعِّرْ خَدَّكَ لِلنَّاسِ وَلَا تَمْشِ فِي الْأَرْضِ مَرَحًا إِنَّ اللَّهَ لَا يُحِبُّ كُلَّ مُخْتَالٍ فَخُورٍ﴾

﴿وَاقْصِدْ فِي مَشْيِكَ وَاغْضُضْ مِنْ صَوْتِكَ إِنَّ أَنْكَرَ الْأَصْوَاتِ لَصَوْتُ الْحَمِيرِ﴾''',
  ),
];

/// مقالات قصيرة — نصوص نبوية وقرآنية مع وقفات موجزة.
const List<Khutba> kMaqalat = [
  Khutba(
    title: 'طوبى للغرباء',
    speaker: 'وقفة مع حديث الغرباء',
    occasion: 'الحديث الذي سُمي التطبيق باسمه',
    source: 'رواه مسلم',
    tag: 'إيمانيات',
    readMinutes: 3,
    thumb: 'assets/art/thumb_khutba1.png',
    text: '''قال رسول الله ﷺ: «بَدَأَ الْإِسْلَامُ غَرِيبًا، وَسَيَعُودُ كَمَا بَدَأَ غَرِيبًا، فَطُوبَى لِلْغُرَبَاءِ» — رواه مسلم.

الغربة هنا ليست غربة الأوطان، بل غربة التمسك بالدين حين يقلّ المتمسكون، وثبات القلب على الطاعة حين تكثر الصوارف.

وفي رواية عند أحمد سُئل: من الغرباء يا رسول الله؟ قال: «الَّذِينَ يُصْلِحُونَ إِذَا فَسَدَ النَّاسُ».

فمن وجد في نفسه وحشة الطريق وقلة الرفيق، فليبشر — فالوعد «طوبى»: شجرة في الجنة، وقيل: طيب العيش والحال.

اللهم اجعلنا من الغرباء المصلحين، وثبت قلوبنا على دينك.''',
  ),
  Khutba(
    title: 'احفظ الله يحفظك',
    speaker: 'وصية النبي ﷺ لابن عباس',
    occasion: 'وصية جامعة لكل شاب',
    source: 'رواه الترمذي وقال: حسن صحيح',
    tag: 'تزكية النفس',
    readMinutes: 4,
    thumb: 'assets/art/thumb_khutba2.png',
    text: '''عن ابن عباس رضي الله عنهما قال: كنت خلف رسول الله ﷺ يوماً فقال:

«يَا غُلَامُ، إِنِّي أُعَلِّمُكَ كَلِمَاتٍ: احْفَظِ اللَّهَ يَحْفَظْكَ، احْفَظِ اللَّهَ تَجِدْهُ تُجَاهَكَ، إِذَا سَأَلْتَ فَاسْأَلِ اللَّهَ، وَإِذَا اسْتَعَنْتَ فَاسْتَعِنْ بِاللَّهِ.

وَاعْلَمْ أَنَّ الْأُمَّةَ لَوِ اجْتَمَعَتْ عَلَى أَنْ يَنْفَعُوكَ بِشَيْءٍ لَمْ يَنْفَعُوكَ إِلَّا بِشَيْءٍ قَدْ كَتَبَهُ اللَّهُ لَكَ، وَلَوِ اجْتَمَعُوا عَلَى أَنْ يَضُرُّوكَ بِشَيْءٍ لَمْ يَضُرُّوكَ إِلَّا بِشَيْءٍ قَدْ كَتَبَهُ اللَّهُ عَلَيْكَ، رُفِعَتِ الْأَقْلَامُ وَجَفَّتِ الصُّحُفُ».

قال ابن رجب رحمه الله: هذه وصية عظيمة جامعة — من حفظ حدود الله وحقوقه، حفظه الله في دينه ودنياه وأهله وماله.

فاحفظ الله في صلاتك، في نظرك، في لسانك، في مالك — تجده أمامك أينما توجهت.''',
  ),
  Khutba(
    title: 'لا تحزن إن الله معنا',
    speaker: 'وقفة مع آية الغار',
    occasion: 'حين يشتد الخوف ويقل الناصر',
    source: 'التوبة 40',
    tag: 'إيمانيات',
    readMinutes: 3,
    thumb: 'assets/art/thumb_khutba3.png',
    text: '''قال الله تعالى: ﴿إِلَّا تَنْصُرُوهُ فَقَدْ نَصَرَهُ اللَّهُ إِذْ أَخْرَجَهُ الَّذِينَ كَفَرُوا ثَانِيَ اثْنَيْنِ إِذْ هُمَا فِي الْغَارِ إِذْ يَقُولُ لِصَاحِبِهِ لَا تَحْزَنْ إِنَّ اللَّهَ مَعَنَا﴾

رجلان في غار، والطلب على أشده، والأقدام على باب الغار — لو نظر أحدهم تحت قدميه لرآهما.

وفي هذه اللحظة يقول النبي ﷺ لصاحبه أبي بكر: «مَا ظَنُّكَ بِاثْنَيْنِ اللَّهُ ثَالِثُهُمَا؟» — متفق عليه.

هذه المعية — معية الحفظ والنصر — هي حصن المؤمن في كل ضيق: ﴿إِنَّ اللَّهَ مَعَ الَّذِينَ اتَّقَوا وَّالَّذِينَ هُم مُّحْسِنُونَ﴾

فمهما اشتد عليك الأمر، تذكر: من كان الله معه، فمن عليه؟''',
  ),
];

/// قصص من القرآن والسنة الصحيحة.
const List<Khutba> kQisas = [
  Khutba(
    title: 'أصحاب الكهف',
    speaker: 'قصة قرآنية',
    occasion: 'فتية آمنوا بربهم وزدناهم هدى',
    source: 'سورة الكهف 9-26',
    tag: 'ثبات',
    readMinutes: 4,
    thumb: 'assets/art/thumb_khutba1.png',
    text: '''فتيةٌ في مدينةٍ يسودها الشرك، آمنوا بالله وحده، فلما خافوا على دينهم اعتزلوا قومهم:

﴿إِنَّهُمْ فِتْيَةٌ آمَنُوا بِرَبِّهِمْ وَزِدْنَاهُمْ هُدًى * وَرَبَطْنَا عَلَى قُلُوبِهِمْ إِذْ قَامُوا فَقَالُوا رَبُّنَا رَبُّ السَّمَاوَاتِ وَالْأَرْضِ لَن نَّدْعُوَ مِن دُونِهِ إِلَهًا﴾

أووا إلى الكهف، فضرب الله على آذانهم ثلاثمائة سنين وازدادوا تسعاً، تقلّبهم عناية الله ذات اليمين وذات الشمال، والشمس تتزاور عن كهفهم.

ثم بعثهم الله آيةً للناس: أن وعد الله حق، وأن الساعة لا ريب فيها.

الدرس الخالد: من فرّ بدينه إلى الله، تولاه الله بحفظه — والفتوة الحقيقية فتوة الإيمان.''',
  ),
  Khutba(
    title: 'يونس في بطن الحوت',
    speaker: 'قصة نبي',
    occasion: 'النداء الذي ينجّي من كل كرب',
    source: 'الأنبياء 87-88، الصافات 139-148',
    tag: 'فرج',
    readMinutes: 3,
    thumb: 'assets/art/thumb_khutba2.png',
    text: '''خرج يونس عليه السلام من قريته مغاضباً قبل أن يأذن الله له، فركب البحر، فساهم فكان من المُدحَضين، فالتقمه الحوت وهو مُليم.

في ظلمة الليل، وظلمة البحر، وظلمة بطن الحوت — نادى:

﴿لَّا إِلَهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ﴾

قال الله: ﴿فَاسْتَجَبْنَا لَهُ وَنَجَّيْنَاهُ مِنَ الْغَمِّ وَكَذَلِكَ نُنجِي الْمُؤْمِنِينَ﴾

وقال النبي ﷺ: «دَعْوَةُ ذِي النُّونِ إِذْ دَعَا وَهُوَ فِي بَطْنِ الْحُوتِ... لَمْ يَدْعُ بِهَا رَجُلٌ مُسْلِمٌ فِي شَيْءٍ قَطُّ إِلَّا اسْتَجَابَ اللَّهُ لَهُ» — رواه الترمذي.

فما من ضيقٍ إلا وهذا النداء بابه.''',
  ),
  Khutba(
    title: 'الثلاثة وصخرة الغار',
    speaker: 'قصة نبوية صحيحة',
    occasion: 'التوسل إلى الله بصالح الأعمال',
    source: 'متفق عليه',
    tag: 'إخلاص',
    readMinutes: 4,
    thumb: 'assets/art/thumb_khutba3.png',
    text: '''أخبر النبي ﷺ عن ثلاثة نفر ممن كان قبلنا، آواهم المبيت إلى غار، فانحدرت صخرة سدت عليهم بابه، فقالوا: لا ينجيكم منها إلا أن تدعوا الله بصالح أعمالكم.

قال الأول: اللهم كان لي أبوان شيخان كبيران، وكنت لا أُقدّم قبلهما أهلاً ولا مالاً... إن كنتُ فعلتُ ذلك ابتغاء وجهك ففرّج عنا. فانفرجت شيئاً لا يستطيعون الخروج.

وقال الثاني: اللهم كانت لي ابنة عم أحببتها، فلما قدرتُ عليها قالت: اتقِ الله ولا تفض الخاتم إلا بحقه — فقمتُ عنها وهي أحب الناس إلي... ففرّج عنا. فانفرجت غير أنهم لا يستطيعون الخروج.

وقال الثالث: اللهم استأجرتُ أُجراء فأعطيتهم أجرهم غير رجلٍ ترك أجره وذهب، فثمّرته له حتى كثُرت منه الأموال، فجاءني فقلت: كل ما ترى من أجرك... فأخذه كله ولم يترك شيئاً... ففرّج عنا. فانفرجت الصخرة فخرجوا يمشون.

الدرس: عمل صالح خالص تُخبّئه بينك وبين الله — ينفعك يوم لا ينفع مال ولا بنون.''',
  ),
];

class KhutabScreen extends StatefulWidget {
  const KhutabScreen({super.key});

  @override
  State<KhutabScreen> createState() => _KhutabScreenState();
}

class _KhutabScreenState extends State<KhutabScreen> {
  int _tab = 0; // 0 خطب · 1 مقالات · 2 قصص

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    final featured = kKhutab.first;
    final rest = switch (_tab) {
      1 => kMaqalat,
      2 => kQisas,
      _ => kKhutab.skip(1).toList(),
    };
    final sectionTitle = switch (_tab) {
      1 => 'مقالات مختارة',
      2 => 'قصص مؤثرة',
      _ => 'أحدث الخطب',
    };

    return Scaffold(
      appBar: ghurbaAppBar(context, onSettings: () {}),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // العنوان يساراً والزخرفة يميناً — كما في التصميم
          ltr(Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الخطب والمحتوى',
                        style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: c.text)),
                    Text('كلمات تنير القلب',
                        style: TextStyle(fontSize: 15, color: c.textDim)),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset('assets/art/khutab_header.png',
                    width: 130, height: 105, fit: BoxFit.cover),
              ),
            ],
          )),
          const SizedBox(height: 16),

          // التبويبات — «خطب» أولها من اليمين
          Row(
            children: [
              _Tab(
                  label: 'خطب',
                  icon: Icons.mic_outlined,
                  selected: _tab == 0,
                  onTap: () => setState(() => _tab = 0)),
              const SizedBox(width: 8),
              _Tab(
                  label: 'مقالات',
                  icon: Icons.description_outlined,
                  selected: _tab == 1,
                  onTap: () => setState(() => _tab = 1)),
              const SizedBox(width: 8),
              _Tab(
                  label: 'قصص',
                  icon: Icons.menu_book_outlined,
                  selected: _tab == 2,
                  onTap: () => setState(() => _tab = 2)),
            ],
          ),
          const SizedBox(height: 16),

          // الخطبة المميزة (في تبويب الخطب فقط)
          if (_tab == 0)
          GhurbaCard(
            padding: EdgeInsets.zero,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => KhutbaReader(khutba: featured)),
            ),
            child: SizedBox(
              height: 240,
              child: Stack(
                fit: StackFit.expand,
                children: [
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
                      child: Image.asset('assets/art/khutba_lantern.png',
                          fit: BoxFit.cover, width: 240),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: ltr(Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: c.surface,
                            border: Border.all(color: c.cardBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star,
                                  size: 13, color: c.goldLight),
                              const SizedBox(width: 5),
                              Text('خطبة مميزة',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: c.goldLight)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(featured.title,
                            style: GoogleFonts.amiri(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: c.text)),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 240,
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              '${featured.speaker} — ${featured.occasion}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13,
                                  height: 1.6,
                                  color: c.textDim),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: c.gold),
                              ),
                              child: Icon(Icons.menu_book,
                                  size: 22, color: c.goldLight),
                            ),
                            const SizedBox(width: 10),
                            _Chip(
                                icon: Icons.access_time,
                                label:
                                    'قراءة ${arabicDigits(featured.readMinutes)} دقائق'),
                            const SizedBox(width: 8),
                            _Chip(icon: Icons.sell_outlined, label: featured.tag),
                          ],
                        ),
                      ],
                    )),
                  ),
                ],
              ),
            ),
          ),

          SectionHeader(title: sectionTitle),
          for (final khutba in rest)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GhurbaCard(
                padding: const EdgeInsets.all(12),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => KhutbaReader(khutba: khutba)),
                ),
                child: ltr(Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.gold),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Icon(Icons.menu_book,
                          size: 18, color: c.goldLight),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(khutba.title,
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: c.text)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              _Chip(
                                  icon: Icons.access_time,
                                  label:
                                      'قراءة ${arabicDigits(khutba.readMinutes)} دقائق'),
                              const SizedBox(width: 6),
                              _Chip(
                                  icon: Icons.sell_outlined,
                                  label: khutba.tag),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(khutba.thumb,
                          width: 92, height: 68, fit: BoxFit.cover),
                    ),
                  ],
                )),
              ),
            ),
          const SizedBox(height: 8),
          Center(
            child: Text(
                'المحتوى يُثرى عبر التحديثات إن شاء الله',
                style: TextStyle(fontSize: 12, color: c.textDim)),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? c.card : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? c.gold : c.cardBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16, color: selected ? c.goldLight : c.textDim),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                      color: selected ? c.goldLight : c.textDim)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: c.textDim),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, color: c.textDim)),
        ],
      ),
    );
  }
}

class KhutbaReader extends StatelessWidget {
  final Khutba khutba;

  const KhutbaReader({super.key, required this.khutba});

  @override
  Widget build(BuildContext context) {
    final c = context.gc;
    return Scaffold(
      appBar: AppBar(
        title: Text(khutba.title,
            style: GoogleFonts.amiri(
                fontSize: 20, fontWeight: FontWeight.bold, color: c.gold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Text(khutba.speaker,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: c.goldLight)),
                Text(khutba.occasion,
                    style: TextStyle(fontSize: 12, color: c.textDim)),
              ],
            ),
          ),
          const Divider(height: 32),
          Text(khutba.text,
              style: quranStyle(context, size: 20, height: 2.0)),
          const SizedBox(height: 16),
          Text('المصدر: ${khutba.source}',
              style: TextStyle(fontSize: 12, color: c.textDim)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

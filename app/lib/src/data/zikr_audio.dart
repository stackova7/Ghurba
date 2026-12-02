/// روابط التلاوة الصوتية للأذكار — من الموقع الرسمي لكتاب حصن المسلم
/// (hisnmuslim.com) الذي يوفرها مجاناً للنشر الدعوي.
/// المطابقة تمت آلياً بنص الذكر ثم رُوجعت يدوياً (tool/match_dua_audio.dart).
/// الأذكار غير الموجودة هنا (أدعية قرآنية ليست في الكتاب) يُخفى زر استماعها.
const Map<String, String> kZikrAudio = {
  // أذكار الصباح والمساء
  'sm1': 'https://www.hisnmuslim.com/audio/ar/75.mp3', // آية الكرسي
  'sm2': 'https://www.hisnmuslim.com/audio/ar/76.mp3', // الإخلاص والمعوذتان
  'sm3': 'https://www.hisnmuslim.com/audio/ar/76.mp3',
  'sm4': 'https://www.hisnmuslim.com/audio/ar/76.mp3',
  'sm5': 'https://www.hisnmuslim.com/audio/ar/77.mp3', // أصبحنا وأصبح الملك
  'sm6': 'https://www.hisnmuslim.com/audio/ar/78.mp3', // اللهم بك أصبحنا
  'sm7': 'https://www.hisnmuslim.com/audio/ar/79.mp3', // سيد الاستغفار
  'sm8': 'https://www.hisnmuslim.com/audio/ar/87.mp3', // رضيت بالله رباً
  'sm9': 'https://www.hisnmuslim.com/audio/ar/86.mp3', // بسم الله الذي لا يضر
  'sm10': 'https://www.hisnmuslim.com/audio/ar/88.mp3', // يا حي يا قيوم
  'sm11': 'https://www.hisnmuslim.com/audio/ar/91.mp3', // سبحان الله وبحمده ١٠٠
  'sm12': 'https://www.hisnmuslim.com/audio/ar/93.mp3', // لا إله إلا الله وحده
  'sm13': 'https://www.hisnmuslim.com/audio/ar/83.mp3', // حسبي الله
  'sm14': 'https://www.hisnmuslim.com/audio/ar/97.mp3', // أعوذ بكلمات الله التامات
  // بعد الصلاة
  'bs1': 'https://www.hisnmuslim.com/audio/ar/66.mp3', // أستغفر الله + اللهم أنت السلام
  'bs2': 'https://www.hisnmuslim.com/audio/ar/67.mp3', // لا إله إلا الله + اللهم لا مانع
  'bs3': 'https://www.hisnmuslim.com/audio/ar/69.mp3', // التسبيحات وتمام المائة
  'bs4': 'https://www.hisnmuslim.com/audio/ar/75.mp3', // آية الكرسي
  'bs5': 'https://www.hisnmuslim.com/audio/ar/76.mp3', // المعوذات
  'bs6': 'https://www.hisnmuslim.com/audio/ar/59.mp3', // اللهم أعني على ذكرك
  // للقلق
  'q1': 'https://www.hisnmuslim.com/audio/ar/120.mp3', // دعاء الهم والحزن
  'q2': 'https://www.hisnmuslim.com/audio/ar/122.mp3', // دعاء الكرب
  'q3': 'https://www.hisnmuslim.com/audio/ar/121.mp3', // أعوذ بك من الهم والحزن
  'q4': 'https://www.hisnmuslim.com/audio/ar/123.mp3', // اللهم رحمتك أرجو
  'q5': 'https://www.hisnmuslim.com/audio/ar/124.mp3', // دعاء ذي النون
  'q6': 'https://www.hisnmuslim.com/audio/ar/128.mp3', // حسبنا الله ونعم الوكيل
  // للاستغفار
  'i1': 'https://www.hisnmuslim.com/audio/ar/79.mp3', // سيد الاستغفار
  'i2': 'https://www.hisnmuslim.com/audio/ar/250.mp3', // أستغفر الله العظيم
  'i3': 'https://www.hisnmuslim.com/audio/ar/195.mp3', // رب اغفر لي وتب علي
  'i4': 'https://www.hisnmuslim.com/audio/ar/96.mp3', // أستغفر الله وأتوب إليه
  // قبل النوم
  'n1': 'https://www.hisnmuslim.com/audio/ar/105.mp3', // باسمك اللهم أموت وأحيا
  'n2': 'https://www.hisnmuslim.com/audio/ar/75.mp3', // آية الكرسي
  'n3': 'https://www.hisnmuslim.com/audio/ar/111.mp3', // اللهم أسلمت نفسي إليك
  'n4': 'https://www.hisnmuslim.com/audio/ar/102.mp3', // باسمك ربي وضعت جنبي
  'n5': 'https://www.hisnmuslim.com/audio/ar/106.mp3', // تسبيح النوم
  'n6': 'https://www.hisnmuslim.com/audio/ar/104.mp3', // اللهم قني عذابك
  // للشكر
  'sh1': 'https://www.hisnmuslim.com/audio/ar/59.mp3', // اللهم أعني على ذكرك
  'sh2': 'https://www.hisnmuslim.com/audio/ar/81.mp3', // اللهم ما أصبح بي من نعمة
  'sh3': 'https://www.hisnmuslim.com/audio/ar/218.mp3', // الحمد لله الذي بنعمته
  'sh4': 'https://www.hisnmuslim.com/audio/ar/181.mp3', // الحمد لله حمداً كثيراً
  // للهداية
  'h5': 'https://www.hisnmuslim.com/audio/ar/30.mp3', // اللهم رب جبرائيل
  // دعاء اليوم
  'd2': 'https://www.hisnmuslim.com/audio/ar/235.mp3', // ربنا آتنا في الدنيا حسنة
  'd6': 'https://www.hisnmuslim.com/audio/ar/59.mp3', // اللهم أعني على ذكرك
};

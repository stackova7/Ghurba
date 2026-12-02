# غرباء · Ghurba

[العربية](#العربية) · [English](#english) · [Google Play](https://play.google.com/store/apps/details?id=com.ghurba.app&gl=IQ)

حساب المطوّر على فيسبوك · Developer on Facebook — [@Ahmeddev23](https://www.facebook.com/Ahmeddev23)

<p align="center">
  <img src="docs/screenshots/1_home.png" width="28%" alt="الرئيسية ومواقيت الصلاة · Home and prayer times">
  <img src="docs/screenshots/2_quran.png" width="28%" alt="فهرس القرآن · Quran index">
  <img src="docs/screenshots/3_reader.png" width="28%" alt="شاشة القراءة · Quran reader">
</p>

## العربية

**غرباء** تطبيق أندرويد يجمع المصحف والتفسير الميسّر والتلاوات والأذكار ومواقيت الصلاة. يمكنك متابعة وِردك من حيث توقفت، ومعرفة موعد الصلاة القادمة من شاشة الهاتف الرئيسية.

- **قراءة القرآن** بالرسم العثماني، مع البحث في الآيات والرجوع إلى تفسيرها. يقسّم التطبيق خطة الختمة إلى وِرد يومي بالصفحات ويحفظ موضع القراءة.
- **الاستماع إلى التلاوات** من مكتبة MP3Quran، مع اختيار القارئ وتنزيل السور للاستماع إليها لاحقًا دون اتصال.
- **الأذكار** من كتاب حصن المسلم في ١٣٢ بابًا، تشمل أذكار الصباح والمساء، مع مسبحة رقمية.
- **الصلاة والقبلة** مع حساب المواقيت على الجهاز، واختيار طريقة الحساب، وتعديل التوقيت بالدقائق لكل صلاة. تعرض أداة الشاشة الرئيسية الصلاة القادمة ووقتها والتاريخ الهجري.

نص القرآن والتفسير وأذكار حصن المسلم مضمّنة في التطبيق. يحتاج بث التلاوات وتنزيلها أول مرة إلى اتصال بالإنترنت.

### الترخيص

يخضع الكود المصدري الأصلي لتطبيق غرباء ولوحة إدارته لرخصة MIT. يمكنك استخدام الكود وتعديله وتوزيعه، بما في ذلك الاستخدام التجاري، بشرط تضمين إشعار حقوق النشر ونص الإذن في جميع النسخ أو الأجزاء الجوهرية من الكود. يُقدَّم الكود دون ضمان. [نص رخصة MIT](LICENSE)

تخضع مكتبات الجهات الأخرى وموادها، بما فيها بيانات المصحف والتفسير والتسجيلات الصوتية والصور، لشروط أصحاب الحقوق المعنيين.

## English

**Ghurba** is an Android app for reading the Quran, listening to recitations, keeping up with daily adhkar (remembrances), and checking prayer times. Pick up a reading session where you left off or glance at the home-screen widget to see when the next prayer begins.

- **Quran reader** with Uthmani script, verse search, and Al-Muyassar tafsir. A reading plan divides the Quran into daily page ranges and saves your place.
- **Recitations** from the MP3Quran catalogue. Choose a reciter and download individual surahs for offline listening.
- **Daily remembrances** from the 132 chapters of Hisn al-Muslim, including morning and evening adhkar, alongside a digital tasbih counter.
- **Prayer times and Qibla** with on-device prayer calculations, selectable calculation methods, and minute adjustments for each prayer. The Android widget shows the next prayer, its time, and the Hijri date.

The Quran text, tafsir, and Hisn al-Muslim are bundled with the app. Streaming a recitation or downloading it for the first time requires an internet connection.

### License

Ghurba’s original application and admin panel source code is licensed under the MIT License. You may use, modify, and distribute the code, including commercially, provided you include the copyright and permission notices in all copies or substantial portions of the code. The code is provided without warranty. [Full MIT License](LICENSE)

Third-party libraries and content, including Quran and tafsir datasets, audio recordings, and images, remain subject to their respective rights holders’ terms.

## تشغيل أندرويد · Run on Android

ثبّت Flutter ‏3.41.9 وأدوات تطوير أندرويد وJDK 17، ثم وصّل هاتفًا مع تفعيل تصحيح USB أو شغّل محاكيًا. نفّذ الأوامر من جذر المستودع.

Use Flutter 3.41.9, the Android SDK, and JDK 17. Connect a phone with USB debugging enabled or start an Android emulator, then run these commands from the repository root.

```sh
cd app
flutter pub get
flutter devices
flutter run
```

لإنشاء ملف APK تجريبي، نفّذ الأمر التالي من مجلد `app`. ستجده في `build/app/outputs/flutter-apk/app-debug.apk`.

To build a debug APK, run this command from `app`. The output is `build/app/outputs/flutter-apk/app-debug.apk`.

```sh
flutter build apk --debug
```

## دليل الملفات · Repository guide

| المسار / Path | العربية | English |
| --- | --- | --- |
| [app/lib](app/lib) | شاشات Flutter وخدمات القراءة والصوت والمواقيت | Flutter screens and services for reading, audio, and prayer times |
| [app/assets](app/assets) | نصوص المصحف والتفسير والأذكار وموارد الصوت والصور | Bundled Quran text, tafsir, adhkar, audio, and artwork |
| [app/android](app/android) | إعدادات بناء أندرويد وأداة الشاشة الرئيسية بلغة Kotlin | Android build configuration and the Kotlin home-screen widget |
| [admin](admin) | نماذج المحتوى وإدارة النشر وواجهات القراءة | Content models, editorial tools, and a read-only content API |

## لوحة المحتوى الاختيارية · Optional content panel

يعمل التطبيق بإعداداته الافتراضية دون خادم خاص. لإضافة أذكار أو تسجيلات من لوحتك، ادمج ملفات `admin/` في مشروع Laravel 12 مجهّز بـ Filament 3.3 ومسارات API، واضبط قاعدة البيانات. بعد نشر اللوحة، ضع عنوانها الأساسي في `kAdminBaseUrl` وأعِد بناء التطبيق. [دليل التثبيت على cPanel](admin/دليل-التثبيت-على-cPanel.md) · [إعداد الاتصال](app/lib/src/services/remote_content.dart)

The app runs with the content panel disabled by default. To publish additional adhkar or audio, install Filament 3.3 in a Laravel 12 application, enable API routing, and merge the models, resources, migrations, seeder, and routes from `admin/`. Configure the database, run the migrations, and create a Filament user. After deployment, set `kAdminBaseUrl` to the panel’s base URL and rebuild the app. [Panel installation guide in Arabic](admin/دليل-التثبيت-على-cPanel.md) · [Client configuration](app/lib/src/services/remote_content.dart)

| API | الاستجابة / Response |
| --- | --- |
| `GET /api/v1/adhkar` | تصنيفات الأذكار المنشورة ونصوصها · Published categories and their adhkar |
| `GET /api/v1/audio` | التسجيلات المنشورة وروابطها · Published audio entries and their media URLs |

## مصادر المحتوى · Content credits

تأتي تلاوات القرّاء من مكتبة MP3Quran. يتضمّن قسم الأذكار مواد من «حصن المسلم» للشيخ سعيد بن علي القحطاني. يستخدم قارئ القرآن خدمة AlQuran Cloud عند الحاجة إلى جلب النص عبر الشبكة.

Recitations come from MP3Quran. The adhkar collection includes *Hisn al-Muslim* by Saʿid ibn ʿAli al-Qahtani. The Quran reader uses AlQuran Cloud when fetching text over the network. [MP3Quran](https://mp3quran.net/) · [Hisn al-Muslim](https://www.hisnmuslim.com/) · [AlQuran Cloud](https://alquran.cloud/)

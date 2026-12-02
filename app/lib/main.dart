import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import 'src/l10n.dart';
import 'src/prefs.dart';
import 'src/services/crash_log.dart';
import 'src/services/notifications.dart';
import 'src/theme.dart';
import 'src/ui/onboarding.dart';
import 'src/ui/shell.dart';

// ملاحظة نشر: عند التجهيز لمتجر Google Play أضف Firebase Crashlytics
// (يحتاج حساب Firebase وملف google-services.json) — السجل المحلي
// في CrashLog يغطي مرحلة التطوير والتجربة.

/// مهمة الخلفية الدورية: إعادة جدولة التنبيهات وتحديث الويدجت
/// حتى لو لم يُفتح التطبيق لأسابيع.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await AdhanNotifications.rescheduleFromPrefs();
      return true;
    } catch (e, st) {
      await CrashLog.record('background task: $e', st);
      return false;
    }
  });
}

Future<void> _registerBackgroundRefresh() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(
      'ghurba_refresh',
      'ghurba_refresh',
      frequency: const Duration(hours: 12),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
  } catch (e, st) {
    CrashLog.record('workmanager init: $e', st);
  }
}

Future<void> main() async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // التقاط كل الأخطاء غير المعالجة في السجل المحلي.
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      CrashLog.record(details.exceptionAsString(), details.stack);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      CrashLog.record(error, stack);
      return true;
    };

    final prefs = await AppPrefs.load();
    await _registerBackgroundRefresh();

    runApp(ProviderScope(
      overrides: [appPrefsProvider.overrideWithValue(prefs)],
      child: const GhurbaApp(),
    ));
  }, (error, stack) {
    CrashLog.record(error, stack);
  });
}

class GhurbaApp extends ConsumerWidget {
  const GhurbaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(darkModeProvider);
    // الخطوط المختارة — تغييرها يعيد بناء التطبيق كاملاً بالخط الجديد.
    AppFonts.quran = ref.watch(quranFontProvider);
    final uiFont = ref.watch(uiFontProvider);
    AppFonts.ui = uiFont;
    // ثيم الألوان المختار + لون التمييز المخصص.
    final themeId = ref.watch(themeIdProvider);
    AppTheme.id = themeId;
    final accent = ref.watch(accentColorProvider);
    AppTheme.accent = accent;
    // اللغة: تحدد نصوص الواجهة والاتجاه (RTL للعربية والأردية والفارسية والبشتو).
    final lang = ref.watch(languageProvider);
    L10n.lang = lang;
    return MaterialApp(
      title: 'غرباء',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(
          dark: dark, uiFont: uiFont, themeId: themeId, accent: accent),
      locale: Locale(lang),
      // اللغات التي تدعمها flutter_localizations (لعناصر Material القياسية).
      supportedLocales: const [
        Locale('ar'), Locale('en'), Locale('ur'), Locale('id'),
        Locale('tr'), Locale('fr'), Locale('fa'), Locale('ms'),
        Locale('bn'), Locale('hi'), Locale('es'), Locale('ru'),
        Locale('de'), Locale('zh'), Locale('pt'), Locale('sw'),
        Locale('ps'), Locale('bs'), Locale('it'),
      ],
      // اتجاه الواجهة يتبع اللغة صراحةً.
      builder: (context, child) => Directionality(
        textDirection:
            L10n.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (locale, supported) {
        // نستخدم لغتنا المختارة دائماً؛ إن لم تُدعم في flutter_localizations
        // نرجع للإنجليزية لتفادي التعطل.
        const flutterSupported = {
          'ar', 'en', 'ur', 'id', 'tr', 'fr', 'fa', 'ms', 'bn', 'hi',
          'es', 'ru', 'de', 'zh', 'pt', 'sw', 'ps', 'bs', 'it'
        };
        return flutterSupported.contains(lang)
            ? Locale(lang)
            : const Locale('en');
      },
      home: ref.read(appPrefsProvider).onboarded
          ? const HomeShell()
          : const OnboardingScreen(),
    );
  }
}

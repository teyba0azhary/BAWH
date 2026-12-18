import 'package:flutter/material.dart';

/// حالة الإعدادات (State) في مكان واحد (Jana)
///
/// ChangeNotifier: لما تتغير قيمة نسوي notifyListeners()
/// وكل Widget يسمع (ListenableBuilder) يعيد بناء نفسه.
///
/// ملاحظة مهمة: القيم محفوظة في الذاكرة فقط (تنمسح لو قفلنا التطبيق)،
/// وحاليًا تأثيرها داخل شاشة الإعدادات بس. ربط المظهر بـ MyApp
/// أو الصوت ومدة الاستماع بشاشات الزميلات يحتاج تنسيق مع Teyba.
class SettingsController extends ChangeNotifier {
  SettingsController._();

  /// نسخة وحدة مشتركة (Singleton) عشان أي شاشة تقرأ نفس القيم
  static final SettingsController instance = SettingsController._();

  /// المظهر: داكن / فاتح / تلقائي (حسب الجوال)
  ThemeMode themeMode = ThemeMode.dark;

  /// نطق الكلمات: تحويل الإشارة إلى صوت
  bool speakWords = true;

  /// إيقاف الاستماع بعد الصمت (بالثواني)
  int silenceTimeoutSeconds = 10;

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  void setSpeakWords(bool value) {
    speakWords = value;
    notifyListeners();
  }

  void setSilenceTimeout(int seconds) {
    silenceTimeoutSeconds = seconds;
    notifyListeners();
  }
}
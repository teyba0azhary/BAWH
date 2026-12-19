import 'package:flutter/material.dart';

import '../../app_theme.dart';

/// ألوان شاشات Jana حسب المظهر (داكن / فاتح)
///
/// بدل ما نكتب Colors.white أو AppColors.card مباشرة في الشاشات،
/// نطلب اللون من هنا: JanaPalette.of(context).title
/// فلو المظهر فاتح يرجع لون غامق للنص، ولو داكن يرجع أبيض.
class JanaPalette {
  const JanaPalette({
    required this.background,
    required this.card,
    required this.title,
    required this.body,
    required this.divider,
  });

  final Color background; // خلفية الشاشة
  final Color card; // البطاقات والحقول
  final Color title; // النصوص الرئيسية والعناوين
  final Color body; // النصوص الثانوية والـ hints
  final Color divider; // الخطوط الفاصلة

  static const dark = JanaPalette(
    background: AppColors.background,
    card: AppColors.card,
    title: Colors.white,
    body: AppColors.text,
    divider: AppColors.secondary,
  );

  static const light = JanaPalette(
    background: Color(0xFFF3F6FA),
    card: Colors.white,
    title: AppColors.background,
    body: AppColors.secondary,
    divider: Color(0xFFDDE3EC),
  );

  /// يرجّع الألوان المناسبة للمظهر الحالي
  static JanaPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

/// الثيم الفاتح (نفس ألوان الهوية بس الخلفية فاتحة)
/// ملاحظة: الأفضل ينتقل لـ app_theme.dart بعد التنسيق مع Teyba.
final bawhLightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: JanaPalette.light.background,
  colorScheme: const ColorScheme.light(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: Colors.white,
    error: AppColors.sos,
  ),
);

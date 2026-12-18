import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'routes.dart';

void main() {
  runApp(const MyApp());
}

const pageTitles = <String, String>{
  AppRoutes.createAccount: 'إنشاء حساب',
  AppRoutes.login: 'تسجيل الدخول',
  AppRoutes.settings: 'الإعدادات',
  AppRoutes.connectGlove: 'توصيل القفاز',
  AppRoutes.calibration: 'معايرة القفاز',
  AppRoutes.home: 'الرئيسية',
  AppRoutes.translation: 'الترجمة',
  AppRoutes.listening: 'وضع الاستماع',
  AppRoutes.homeControl: 'التحكم بالمنزل',
  AppRoutes.confirmCommand: 'تأكيد الأمر',
  AppRoutes.commandStatus: 'حالة الأمر',
  AppRoutes.sos: 'الطوارئ',
  AppRoutes.alertSent: 'حالة الاستغاثة',
  AppRoutes.addCaregiver: 'إضافة مساعد',
  AppRoutes.savedCaregivers: 'المساعدون',
};

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BAWH',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.welcome,

      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },

      routes: {
        AppRoutes.welcome: (_) => const RouteTestScreen(),

        for (final page in pageTitles.entries)
          page.key: (_) => Scaffold(
            appBar: AppBar(title: Text(page.value)),
            body: Center(child: Text(page.value)),
          ),
      },
    );
  }
}

class RouteTestScreen extends StatelessWidget {
  const RouteTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BAWH | بَوْح')),
      body: ListView(
        children: [
          for (final page in pageTitles.entries)
            ListTile(
              title: Text(page.value),
              trailing: const Icon(Icons.chevron_left),
              onTap: () {
                Navigator.pushNamed(context, page.key);
              },
            ),
        ],
      ),
    );
  }
}
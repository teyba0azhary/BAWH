
import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'routes.dart';

// Teyba Screens
import 'screens/Teyba/connect_glove_screen.dart';
import 'screens/Teyba/calibration_screen.dart';
import 'screens/Teyba/home_screen.dart';
import 'screens/Teyba/translation_screen.dart';

// Jood Screens
import 'screens/Jood/listening_screen.dart';
import 'screens/Jood/home_control_screen.dart';
import 'screens/Jood/confirm_command_screen.dart';
import 'screens/Jood/command_status_screen.dart';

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

        // Teyba Routes
        AppRoutes.connectGlove: (_) => const ConnectGloveScreen(),
        AppRoutes.calibration: (_) => const CalibrationScreen(),
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.translation: (_) => const TranslationScreen(),

        // Jood Routes
        AppRoutes.listening: (_) => const ListeningScreen(),
        AppRoutes.homeControl: (_) => const HomeControlScreen(),
        AppRoutes.confirmCommand: (_) => const ConfirmCommandScreen(),
        AppRoutes.commandStatus: (_) => const CommandStatusScreen(),

        // Temporary Routes
        for (final page in pageTitles.entries)
          if (page.key != AppRoutes.connectGlove &&
              page.key != AppRoutes.calibration &&
              page.key != AppRoutes.home &&
              page.key != AppRoutes.translation &&
              page.key != AppRoutes.listening &&
              page.key != AppRoutes.homeControl &&
              page.key != AppRoutes.confirmCommand &&
              page.key != AppRoutes.commandStatus)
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

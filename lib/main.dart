
import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'routes.dart';

// Jana Screens
import 'screens/Jana/welcome_screen.dart';
import 'screens/Jana/create_account_screen.dart';
import 'screens/Jana/login_screen.dart';
import 'screens/Jana/settings_screen.dart';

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

// Afnan Screens
import 'screens/Afnan/sos_screen.dart';
import 'screens/Afnan/alert_sent_screen.dart';
import 'screens/Afnan/add_caregiver_screen.dart';
import 'screens/Afnan/saved_caregivers_screen.dart';
import 'screens/Jana/settings_controller.dart';

void main() {
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'BAWH',
          debugShowCheckedModeBanner: false,

          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settings.themeMode,

          initialRoute: AppRoutes.welcome,

          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            );
          },

          routes: {
            // Jana Routes
            AppRoutes.welcome: (_) => const WelcomeScreen(),
            AppRoutes.createAccount: (_) => const CreateAccountScreen(),
            AppRoutes.login: (_) => const LoginScreen(),
            AppRoutes.settings: (_) => const SettingsScreen(),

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

            // Afnan Routes
            AppRoutes.sos: (_) => const SosScreen(),
            AppRoutes.alertSent: (_) => const AlertSentScreen(),
            AppRoutes.addCaregiver: (_) => const AddCaregiverScreen(),
            AppRoutes.savedCaregivers: (_) => const SavedCaregiversScreen(),
          },
        );
      },
    );
  }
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

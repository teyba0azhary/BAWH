// Alternate entry point. The team's main.dart stays unchanged.
import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../main.dart' show RouteTestScreen, pageTitles;
import '../../routes.dart';
import 'add_caregiver_screen.dart';
import 'alert_sent_screen.dart';
import 'sos_screen.dart';
import 'saved_caregivers_screen.dart';

void main() => runApp(const AfnanPreview());

class AfnanPreview extends StatelessWidget {
  const AfnanPreview({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.darkTheme,
    builder: (_, child) =>
        Directionality(textDirection: TextDirection.rtl, child: child!),
    initialRoute: AppRoutes.savedCaregivers,
    routes: {
      AppRoutes.welcome: (_) => const RouteTestScreen(),
      for (final page in pageTitles.entries)
        page.key: (_) => Scaffold(
          appBar: AppBar(title: Text(page.value)),
          body: Center(child: Text(page.value)),
        ),
      AppRoutes.addCaregiver: (_) => const AddCaregiverScreen(),
      AppRoutes.alertSent: (_) => const AlertSentScreen(),
      AppRoutes.sos: (_) => const SosScreen(),
      AppRoutes.savedCaregivers: (_) => const SavedCaregiversScreen(),
    },
  );
}

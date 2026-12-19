
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bawh/main.dart';
import 'package:bawh/routes.dart';
import 'package:bawh/screens/Jana/welcome_screen.dart';
import 'package:bawh/screens/Jana/login_screen.dart';

void main() {
  testWidgets('BAWH startup and login navigation test', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Start BAWH application.
    await tester.pumpWidget(const MyApp());

    // Verify that the welcome screen is displayed.
    expect(find.byType(WelcomeScreen), findsOneWidget);

    // Verify that all 16 application routes are registered.
    final app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );

    expect(app.initialRoute, AppRoutes.welcome);

    expect(
      app.routes!.keys,
      unorderedEquals([
        AppRoutes.welcome,
        AppRoutes.createAccount,
        AppRoutes.login,
        AppRoutes.settings,
        AppRoutes.connectGlove,
        AppRoutes.calibration,
        AppRoutes.home,
        AppRoutes.translation,
        AppRoutes.listening,
        AppRoutes.homeControl,
        AppRoutes.confirmCommand,
        AppRoutes.commandStatus,
        AppRoutes.sos,
        AppRoutes.alertSent,
        AppRoutes.addCaregiver,
        AppRoutes.savedCaregivers,
      ]),
    );

    // Wait for the splash animation.
    await tester.pumpAndSettle();

    // Open authentication options.
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();

    // Navigate to the login screen.
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}

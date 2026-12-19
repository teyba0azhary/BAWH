import 'package:bawh/app_theme.dart';
import 'package:bawh/routes.dart';
import 'package:bawh/data/mock_data.dart';
import 'package:bawh/screens/Afnan/add_caregiver_screen.dart';
import 'package:bawh/screens/Afnan/preview.dart';
import 'package:bawh/screens/Afnan/saved_caregivers_screen.dart';
import 'package:bawh/screens/Afnan/sos_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// Test-only dev dependency. Team policy keeps Afnan's tests next to her screens.
// ignore: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'RTL pages fit compact phones, landscape, tablets and larger text',
    (t) async {
      addTearDown(() => t.binding.setSurfaceSize(null));
      for (final size in const [
        Size(320, 568),
        Size(640, 360),
        Size(800, 1100),
      ]) {
        await t.binding.setSurfaceSize(size);
        for (final screen in const [
          AddCaregiverScreen(),
          SavedCaregiversScreen(),
          SosScreen(),
        ]) {
          await t.pumpWidget(
            MaterialApp(
              key: UniqueKey(),
              theme: AppTheme.darkTheme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(1.3)),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              ),
              home: screen,
            ),
          );
          await t.pumpAndSettle();
          expect(
            Directionality.of(t.element(find.byType(Scaffold))),
            TextDirection.rtl,
          );
          await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
      }
    },
  );

  testWidgets('App inactivity cancels a hold even if the finger stays down', (
    t,
  ) async {
    await t.pumpWidget(const AfnanPreview());
    await t.pumpAndSettle();
    await t.tap(find.text('SOS'));
    await t.pumpAndSettle();
    final press = await t.startGesture(
      t.getCenter(find.byKey(const ValueKey('sos-hold'))),
    );
    await t.pump(const Duration(seconds: 1));
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final state in ['inactive', 'resumed']) {
      await messenger.handlePlatformMessage(
        SystemChannels.lifecycle.name,
        const StringCodec().encodeMessage('AppLifecycleState.$state'),
        (_) {},
      );
    }
    await t.pump(const Duration(seconds: 3));
    await press.up();
    await t.pumpAndSettle();
    expect(find.byType(SosScreen), findsOneWidget);
    expect(find.text('استمر بالضغط...'), findsNothing);
  });

  testWidgets('Direct add route shows list, rapid double tap saves once', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(412, 920));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final before = MockData.caregivers.length;
    await t.pumpWidget(const AfnanPreview());
    await t.pumpAndSettle();
    Navigator.of(t.element(find.byType(SavedCaregiversScreen)))
        .pushNamed(AppRoutes.addCaregiver);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'أمي');
    await t.enterText(find.byType(TextFormField).last, '0509876543');
    await t.tap(find.byType(DropdownButtonFormField<String>));
    await t.pumpAndSettle();
    await t.tap(find.text('الأم').last);
    await t.pumpAndSettle();
    await t.tap(find.text('حفظ البيانات'));
    await t.tap(find.text('حفظ البيانات'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(MockData.caregivers.length, before + 1);
    expect(find.byType(SavedCaregiversScreen), findsOneWidget);
  });
}

import 'package:bawh/app_theme.dart';
import 'package:bawh/data/mock_data.dart';
import 'package:bawh/routes.dart';
import 'package:bawh/screens/Afnan/sos_screen.dart';
import 'package:flutter/material.dart';
// Test-only dev dependency. Team policy keeps Afnan's tests next to her screens.
// ignore: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';

void main() {
  final button = find.byKey(const ValueKey('sos-hold'));
  final seed = List.of(MockData.caregivers);
  final requests = <AlertRequest>[];
  setUp(() {
    requests.clear();
    MockData.caregivers
      ..clear()
      ..addAll(seed);
  });
  Future<void> start(WidgetTester t) async {
    await t.binding.setSurfaceSize(const Size(412, 920));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        builder: (_, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const SosScreen(),
        routes: {
          AppRoutes.savedCaregivers: (_) =>
              const Scaffold(body: Text('قائمة الاختبار')),
        },
        onGenerateRoute: (r) {
          if (r.name != AppRoutes.alertSent) return null;
          requests.add(r.arguments as AlertRequest);
          return MaterialPageRoute(
            builder: (_) => const Scaffold(body: Text('نتيجة الاختبار')),
          );
        },
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('Release at 2999 ms, drag out and cancel never send', (t) async {
    await start(t);
    final pos = t.getCenter(button);
    final press = await t.startGesture(pos);
    await t.pump(const Duration(milliseconds: 2999));
    await press.up();
    await t.pump(const Duration(seconds: 1));
    expect(requests, isEmpty);
    final drag = await t.startGesture(pos);
    await drag.moveBy(const Offset(185, 0));
    await t.pump(const Duration(seconds: 4));
    await drag.up();
    final cancel = await t.startGesture(pos);
    await cancel.cancel();
    await t.pump(const Duration(seconds: 4));
    expect(requests, isEmpty);
  });
  testWidgets('Only the original pointer confirms once after three seconds', (
    t,
  ) async {
    await start(t);
    final pos = t.getCenter(button);
    final a = await t.startGesture(pos, pointer: 4);
    await t.pump();
    final b = await t.startGesture(pos, pointer: 5);
    await b.up();
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(find.text('٢'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1999));
    expect(requests, isEmpty);
    await t.pump(const Duration(milliseconds: 1));
    await a.up();
    await t.pumpAndSettle();
    expect(requests, hasLength(1));
    expect(requests.single.recipients, seed);
    expect(find.text('نتيجة الاختبار'), findsOneWidget);
  });
  testWidgets('Empty list blocks SOS and offers caregiver registration', (
    t,
  ) async {
    await start(t);
    final press = await t.startGesture(t.getCenter(button));
    MockData.caregivers.clear();
    await t.pump(const Duration(seconds: 3));
    await press.up();
    await t.pumpAndSettle();
    expect(requests, isEmpty);
    await t.tap(find.text('إضافة مرافق'));
    await t.pumpAndSettle();
    expect(find.text('قائمة الاختبار'), findsOneWidget);
  });
}

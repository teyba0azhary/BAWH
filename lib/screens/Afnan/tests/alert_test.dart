import 'package:bawh/app_theme.dart';
import 'package:bawh/data/mock_data.dart';
import 'package:bawh/models/caregiver.dart';
import 'package:bawh/routes.dart';
import 'package:bawh/screens/Afnan/alert_sent_screen.dart';
import 'package:bawh/screens/Afnan/preview.dart';
import 'package:bawh/screens/Afnan/sos_screen.dart';
import 'package:flutter/material.dart';
// Test-only dev dependency. Team policy keeps Afnan's tests next to her screens.
// ignore: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';

void main() {
  final contacts = MockData.caregivers;
  final sample = contacts.first;
  const other = Caregiver(
    id: '2',
    name: 'أبي',
    phone: '0500000111',
    relationship: 'الأب',
  );
  setUp(
    () => contacts
      ..clear()
      ..addAll([sample, other]),
  );

  Future<void> load(
    WidgetTester t,
    Widget screen, {
    double width = 412,
    double height = 920,
  }) async {
    await t.binding.setSurfaceSize(Size(width, height));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        builder: (_, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: screen,
        routes: {
          AppRoutes.home: (_) =>
              const Scaffold(body: Text('الرئيسية التجريبية')),
        },
      ),
    );
    await t.pump();
  }

  testWidgets(
    'Partial failure without location, retry excludes success, finish at home',
    (t) async {
      await load(
        t,
        AlertSentScreen(
          request: AlertRequest(contacts, DeliveryDemo.partial, false),
        ),
      );
      expect(find.text('جارٍ الإرسال'), findsNWidgets(2));
      expect(find.text('الموقع غير متاح، الإرسال بدون موقع'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
      expect(find.text('تم الإرسال'), findsOneWidget);
      expect(find.text('فشل الإرسال'), findsOneWidget);
      expect(find.text('تم الإرسال لبعض المرافقين'), findsOneWidget);
      await t.ensureVisible(find.text('إعادة محاولة الإرسال الفاشل'));
      await t.tap(find.text('إعادة محاولة الإرسال الفاشل'));
      await t.pump();
      expect(find.text('تم الإرسال'), findsOneWidget);
      expect(find.text('جارٍ الإرسال'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
      expect(find.text('تم الإرسال'), findsNWidgets(2));
      await t.tap(find.text('تم'));
      await t.pumpAndSettle();
      expect(find.text('الرئيسية التجريبية'), findsOneWidget);
    },
  );

  testWidgets('All fail, then retry restores service', (t) async {
    await load(
      t,
      AlertSentScreen(
        request: AlertRequest(contacts, DeliveryDemo.failed, true),
      ),
    );
    await t.pump(const Duration(seconds: 2));
    expect(find.text('فشل الإرسال'), findsNWidgets(2));
    expect(find.text('تعذّر إرسال التنبيه'), findsOneWidget);
    await t.ensureVisible(find.text('إعادة محاولة الإرسال الفاشل'));
    await t.tap(find.text('إعادة محاولة الإرسال الفاشل'));
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    expect(find.text('تم الإرسال'), findsNWidgets(2));
  });

  testWidgets('No simulated send when the result route is opened directly', (
    t,
  ) async {
    await load(t, const AlertSentScreen());
    expect(find.text('لا يوجد تنبيه نشط'), findsOneWidget);
    expect(find.text('تم الإرسال'), findsNothing);
  });

  testWidgets(
    'Route integration reads updated list, skips deleted contact and works without glove',
    (t) async {
      await t.binding.setSurfaceSize(const Size(412, 920));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(const AfnanPreview());
      await t.pumpAndSettle();
      await t.tap(find.text('SOS'));
      await t.pumpAndSettle();
      final a = await t.startGesture(
        t.getCenter(find.byKey(const ValueKey('sos-hold'))),
      );
      contacts.remove(sample);
      contacts[0] = const Caregiver(
        id: '2',
        name: 'والدي',
        phone: '0500000111',
        relationship: 'الأب',
      );
      await t.pump(const Duration(seconds: 3));
      await a.up();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('والدي'), findsOneWidget);
      expect(find.text(sample.name), findsNothing);
      expect(find.text('الموقع التجريبي مرفق'), findsOneWidget);
      await t.pump(const Duration(seconds: 3));
      await t.pumpAndSettle();
      expect(find.text('تم إرسال التنبيه'), findsOneWidget);
    },
  );
  testWidgets('Small screen and long names scroll without overflow', (t) async {
    contacts.add(
      Caregiver(
        id: '3',
        name: 'اسم طويل ' * 12,
        phone: '0500111222',
        relationship: 'الأم',
      ),
    );
    await load(
      t,
      AlertSentScreen(
        request: AlertRequest(contacts, DeliveryDemo.success, true),
      ),
      width: 320,
      height: 560,
    );
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('تم'));
    expect(t.takeException(), isNull);
  });
}

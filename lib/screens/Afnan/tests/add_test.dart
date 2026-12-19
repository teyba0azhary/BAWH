import 'package:bawh/app_theme.dart';
import 'package:bawh/data/mock_data.dart';
import 'package:bawh/routes.dart';
import 'package:bawh/screens/Afnan/add_caregiver_screen.dart';
import 'package:flutter/material.dart';
// Test-only dev dependency. Team policy keeps Afnan's tests next to her screens.
// ignore: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';

void main() {
  final data = MockData.caregivers;
  final seed = List.of(data);
  setUp(
    () => data
      ..clear()
      ..addAll(seed),
  );

  Future<void> open(WidgetTester t, {bool edit = false}) async {
    await t.binding.setSurfaceSize(const Size(412, 920));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        builder: (_, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: AddCaregiverScreen(caregiver: edit ? data.first : null),
        routes: {
          AppRoutes.savedCaregivers: (_) =>
              const Scaffold(body: Text('قائمة الاختبار')),
        },
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, String label) async {
    final button = find.text(label).last;
    await t.ensureVisible(button);
    await t.pumpAndSettle();
    await t.tap(button);
    await t.pumpAndSettle();
  }

  testWidgets(
    'Required fields, Saudi format, duplicate, Arabic digits and save',
    (t) async {
      await open(t);
      await press(t, 'حفظ البيانات');
      expect(find.text('حدّد صلة القرابة'), findsOneWidget);
      expect(find.text('أدخل اسم المرافق'), findsWidgets);
      expect(data, hasLength(1));
      await t.enterText(find.byType(TextFormField).first, '  أمي  ');
      final dropdown = find.byType(DropdownButtonFormField<String>);
      await t.ensureVisible(dropdown);
      await t.tap(dropdown);
      await t.pumpAndSettle();
      await press(t, 'الأم');
      for (final v in [
        '051234567',
        '0612345678',
        '05a2345678',
        '05123456789',
      ]) {
        await t.enterText(find.byType(TextFormField).last, v);
        await press(t, 'حفظ البيانات');
        expect(find.text('أدخل ١٠ أرقام تبدأ بـ 05'), findsOneWidget);
        expect(data, hasLength(1));
      }
      await t.enterText(find.byType(TextFormField).last, '٠٥٠٠٠٠٠٠٠٠');
      await press(t, 'حفظ البيانات');
      expect(find.text('رقم الجوال مسجّل لمرافق آخر'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).last, '٠٥٠١٢٣٤٥٦٧');
      await press(t, 'حفظ البيانات');
      expect(data, hasLength(2));
      expect(data.last.phone, '0501234567');
      expect(data.last.name, 'أمي');
      expect(data.last.relationship, 'الأم');
      expect(find.text('قائمة الاختبار'), findsOneWidget);
      expect(find.text('تم حفظ بيانات المرافق'), findsOneWidget);
    },
  );

  testWidgets('Edit keeps identity and allows the same phone', (t) async {
    await open(t, edit: true);
    await t.enterText(find.byType(TextFormField).first, 'أختي');
    await press(t, 'حفظ التعديلات');
    expect(data, hasLength(1));
    expect(data.first.id, seed.first.id);
    expect(data.first.name, 'أختي');
    expect(data.first.phone, seed.first.phone);
  });
}

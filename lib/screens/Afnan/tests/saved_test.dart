import 'package:bawh/data/mock_data.dart';
import 'package:bawh/screens/Afnan/preview.dart';
import 'package:flutter/material.dart';
// Test-only dev dependency. Team policy keeps Afnan's tests next to her screens.
// ignore: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'List, edit, add, duplicate on edit, cancel and confirm removal',
    (t) async {
      await t.binding.setSurfaceSize(const Size(412, 920));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(const AfnanPreview());
      await t.pumpAndSettle();
      final contacts = MockData.caregivers;
      Future<void> tap(String label) async {
        await t.scrollUntilVisible(
          find.text(label).first,
          210,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(find.text(label).first);
        await t.pumpAndSettle();
      }

      expect(find.text(contacts.first.name), findsOneWidget);
      await tap('تعديل البيانات');
      await t.enterText(find.byType(TextFormField).first, 'أمي');
      await tap('حفظ التعديلات');
      expect(find.text('أمي'), findsOneWidget);
      await tap('إضافة مرافق آخر');
      await t.enterText(find.byType(TextFormField).first, 'أبي');
      await t.enterText(find.byType(TextFormField).last, '0501112223');
      await t.tap(find.byType(DropdownButtonFormField<String>));
      await t.pumpAndSettle();
      await t.tap(find.text('الأب').last);
      await t.pumpAndSettle();
      await tap('حفظ البيانات');
      expect(contacts.length, 2);
      expect(contacts.last.relationship, 'الأب');
      await t.drag(find.byType(ListView).first, const Offset(0, 800));
      await t.pumpAndSettle();
      await tap('تعديل البيانات');
      await t.enterText(find.byType(TextFormField).last, '0501112223');
      await tap('حفظ التعديلات');
      expect(find.text('رقم الجوال مسجّل لمرافق آخر'), findsOneWidget);
      await t.ensureVisible(find.byTooltip('رجوع'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('رجوع'));
      await t.pumpAndSettle();
      await tap('حذف المرافق');
      await t.tap(find.text('إلغاء'));
      await t.pumpAndSettle();
      expect(contacts.length, 2);
      for (final left in [1, 0]) {
        await tap('حذف المرافق');
        await t.tap(find.text('تأكيد الحذف'));
        await t.pumpAndSettle();
        expect(contacts.length, left);
      }
      expect(find.text('ما أضفت أي مرافق حتى الآن'), findsOneWidget);
      await tap('إضافة مرافق');
      expect(find.byType(TextFormField), findsNWidgets(2));
    },
  );
}

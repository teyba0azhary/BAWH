import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../data/mock_data.dart';
import '../../models/caregiver.dart';
import '../../routes.dart';
import 'caregiver_ui.dart';

class AddCaregiverScreen extends StatefulWidget {
  const AddCaregiverScreen({super.key, this.caregiver, this.fromList = false});
  final bool fromList;
  final Caregiver? caregiver;

  @override
  State<AddCaregiverScreen> createState() => _AddCaregiverScreenState();
}

class _AddCaregiverScreenState extends State<AddCaregiverScreen> {
  final _form = GlobalKey<FormState>();
  late String _name = widget.caregiver?.name ?? '';
  late String _phone = widget.caregiver?.phone ?? '';
  late String? _relation = widget.caregiver?.relationship;
  bool _saved = false;

  String _digits(String text) => text.trim().replaceAllMapped(
    RegExp('[٠-٩۰-۹]'),
    (m) => (m[0]!.codeUnitAt(0) % 16).toString(),
  );

  String? _validatePhone(String? input) {
    final number = _digits(input ?? '');
    if (!RegExp(r'^05[0-9]{8}$').hasMatch(number)) {
      return 'أدخل ١٠ أرقام تبدأ بـ 05';
    }
    final duplicate = MockData.caregivers.any(
      (c) => c.id != widget.caregiver?.id && _digits(c.phone) == number,
    );
    return duplicate ? 'رقم الجوال مسجّل لمرافق آخر' : null;
  }

  void _save() {
    if (_saved || !_form.currentState!.validate()) return;
    final contacts = MockData.caregivers;
    final original = widget.caregiver;
    final index = contacts.indexWhere((c) => c.id == original?.id);
    final contact = Caregiver(
      id: original?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.trim(),
      phone: _digits(_phone),
      relationship: _relation!,
    );
    if (original == null) {
      contacts.add(contact);
    } else if (index >= 0 && contacts[index] == original) {
      contacts[index] = contact;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تغيّرت القائمة، ارجع وافتح بيانات المرافق من جديد'),
        ),
      );
      return;
    }
    _saved = true;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          original == null ? 'تم حفظ بيانات المرافق' : 'تم حفظ التعديلات',
        ),
      ),
    );
    // A form opened directly also needs a way back to the saved list.
    if (widget.fromList) {
      Navigator.pop(context, true);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.savedCaregivers);
    }
  }

  InputDecoration _decoration(String placeholder, [IconData? icon]) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.secondary),
    );
    return InputDecoration(
      filled: true,
      fillColor: AppColors.background,
      hintText: placeholder,
      hintStyle: const TextStyle(color: AppColors.text),
      prefixIcon: icon == null
          ? null
          : Icon(icon, size: 20, color: AppColors.text),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: border,
      border: border,
      errorMaxLines: 3,
      errorStyle: const TextStyle(color: Color(0xffffb4ab), fontSize: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.caregiver != null;
    final relations = {
      'الأم',
      'الأب',
      'الأخ',
      'الأخت',
      'الزوج',
      'الزوجة',
      'الابن',
      'الابنة',
      'صديق',
      'أخرى',
      ?_relation,
    };
    return CaregiverPage(
      title: editing ? 'تعديل بيانات المرافق' : 'بيانات مرافق الطوارئ',
      intro: editing
          ? 'حدّث بيانات الشخص الذي يستقبل تنبيهات الطوارئ.'
          : 'أضف شخصًا تثق به ليستقبل تنبيه الطوارئ وموقعك.',
      children: [
        Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Panel(
            children: [
              const Text('اسم المرافق', style: heading),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _name,
                onChanged: (v) => _name = v,
                textInputAction: TextInputAction.next,
                decoration: _decoration(
                  'أدخل اسم المرافق',
                  Icons.person_outline_rounded,
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'أدخل اسم المرافق' : null,
              ),
              gap,
              const Text('رقم الجوال', style: heading),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _phone,
                onChanged: (v) => _phone = v,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: _decoration('05XXXXXXXX', Icons.phone_outlined),
                validator: _validatePhone,
              ),
              gap,
              const Text('صلة القرابة', style: heading),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _relation,
                isExpanded: true,
                decoration: _decoration('اختر صلة القرابة'),
                icon: const Icon(Icons.keyboard_arrow_down),
                items: [
                  for (final r in relations)
                    DropdownMenuItem(value: r, child: Text(r)),
                ],
                onChanged: (v) => _relation = v,
                validator: (v) => v == null ? 'حدّد صلة القرابة' : null,
              ),
              const Text('أم، أب، أخ، أخت، أخرى', style: hint),
            ],
          ),
        ),
        gap,
        ActionButton(editing ? 'حفظ التعديلات' : 'حفظ البيانات', _save),
        gap,
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: AppColors.primary,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'بيانات المرافق مؤقتة في هذا النموذج. تنبيهات الطوارئ والموقع محاكاة فقط.',
                style: hint,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

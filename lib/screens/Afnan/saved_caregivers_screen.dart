import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../data/mock_data.dart';
import '../../models/caregiver.dart';
import '../../routes.dart';
import 'add_caregiver_screen.dart';
import 'caregiver_ui.dart';

class SavedCaregiversScreen extends StatefulWidget {
  const SavedCaregiversScreen({super.key});

  @override
  State<SavedCaregiversScreen> createState() => _SavedCaregiversScreenState();
}

class _SavedCaregiversScreenState extends State<SavedCaregiversScreen> {
  Future<void> _openForm([Caregiver? contact]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: AppRoutes.addCaregiver),
        builder: (_) => AddCaregiverScreen(caregiver: contact, fromList: true),
      ),
    );
    if (mounted && changed == true) setState(() {});
  }

  Future<void> _remove(Caregiver contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('حذف المرافق؟'),
        content: Text('لن يستقبل ${contact.name} تنبيهات الطوارئ بعد الحذف.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sos,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('تأكيد الحذف'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => MockData.caregivers.remove(contact));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('تم حذف المرافق')));
  }

  @override
  Widget build(BuildContext context) {
    final contacts = MockData.caregivers;
    return CaregiverPage(
      title: 'مرافق الطوارئ',
      intro: 'عند طلب المساعدة، يصل تنبيه الطوارئ إلى مرافقيك ضمن المحاكاة.',
      children: [
        if (contacts.isEmpty)
          const Panel(
            children: [
              Icon(
                Icons.person_add_alt_1_outlined,
                color: AppColors.primary,
                size: 45,
              ),
              gap,
              Text(
                'ما أضفت أي مرافق حتى الآن',
                textAlign: TextAlign.center,
                style: heading,
              ),
              Text(
                'أضف مرافقًا أولًا لتجربة تنبيه الطوارئ.',
                textAlign: TextAlign.center,
                style: hint,
              ),
            ],
          ),
        for (final c in contacts) ...[
          Panel(
            key: ValueKey(c.id),
            children: [
              if (c == contacts.first)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 7,
                      horizontal: 12,
                    ),
                    child: const Text(
                      '✓  المرافق الأساسي',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              gap,
              Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name, style: heading.copyWith(fontSize: 23)),
                        Text(
                          c.phone,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontSize: 17),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 32, color: AppColors.secondary),
              Row(
                children: [
                  const Expanded(child: Text('صلة القرابة', style: hint)),
                  Expanded(child: Text(c.relationship, style: heading)),
                ],
              ),
            ],
          ),
          gap,
          ActionButton(
            'تعديل البيانات',
            () => _openForm(c),
            icon: Icons.edit_outlined,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: AppColors.sos),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              minimumSize: const Size.fromHeight(50),
            ),
            icon: const Icon(Icons.delete_outline, color: Color(0xffff7166)),
            onPressed: () => _remove(c),
            label: const Text('حذف المرافق', style: heading),
          ),
          gap,
        ],
        if (contacts.isEmpty) gap,
        ActionButton(
          contacts.isEmpty ? 'إضافة مرافق' : 'إضافة مرافق آخر',
          () => _openForm(),
          icon: Icons.add,
          secondary: contacts.isNotEmpty,
        ),
        gap,
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.verified_user_outlined,
              color: AppColors.primary,
              size: 18,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'يشمل تنبيه SOS التجريبي كل المرافقين المسجّلين. لا تُرسل رسائل حقيقية.',
                style: hint,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

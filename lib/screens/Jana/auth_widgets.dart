import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_theme.dart';
import 'jana_palette.dart';

/// عناصر مشتركة بين شاشتي إنشاء الحساب وتسجيل الدخول (Jana)
/// فصلناها هنا عشان ما نكرر نفس الكود في الشاشتين.

/// الهيدر الفيروزي أعلى الشاشة: زر رجوع + عنوان + وصف اختياري
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    // المسافة اللي ياخذها شريط الحالة فوق (الساعة والبطارية)
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, topInset + 12, 24, 28),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // زر الرجوع: دائرة داكنة فيها سهم
          // Icons.arrow_back ينعكس تلقائيًا في RTL فيصير يأشر لليمين
          Material(
            color: AppColors.background,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'رجوع',
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.maybePop(context),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.background,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.background,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// حقل إدخال بنفس ستايل Figma: عنوان فوق الحقل + حقل داكن بزوايا دائرية
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    required this.validator,
    this.helperText,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
    this.ltrInput = false,
    this.inputFormatters,
    this.textInputAction = TextInputAction.next,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final String? helperText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;

  /// true للبريد والجوال وكلمة المرور: الكتابة تكون من اليسار لليمين
  final bool ltrInput;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: c.title,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          obscureText: obscureText,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          style: TextStyle(color: c.title, fontSize: 15),
          // الحقول الإنجليزية: نكتب LTR بس نخلي النص على اليمين مثل Figma
          textDirection: ltrInput ? TextDirection.ltr : null,
          textAlign: ltrInput ? TextAlign.right : TextAlign.start,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: c.body.withValues(alpha: 0.6),
              fontSize: 15,
            ),
            helperText: helperText,
            helperStyle: TextStyle(
              color: c.body.withValues(alpha: 0.8),
              fontSize: 12,
            ),
            errorMaxLines: 2,
            // prefixIcon في RTL يطلع على اليمين (بداية السطر)
            prefixIcon: Icon(icon, color: c.body),
            suffixIcon: suffix,
            filled: true,
            fillColor: c.card,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            border: _border(Colors.transparent),
            enabledBorder: _border(Colors.transparent),
            focusedBorder: _border(AppColors.primary),
            // Input Error State في Figma: إطار أحمر + رسالة حمراء
            errorBorder: _border(AppColors.sos),
            focusedErrorBorder: _border(AppColors.sos),
            errorStyle: const TextStyle(color: AppColors.sos, fontSize: 12),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: 1.5),
    );
  }
}

/// زر أساسي ممتلئ بلون primary مع Glow، ويعرض Loading وقت المعالجة
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.45),
            blurRadius: 22,
          ),
        ],
      ),
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          disabledBackgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        // null يعطّل الزر وقت التحميل عشان ما ينضغط مرتين
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.background,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

/// سطر "عندك حساب؟ سجّل دخول" أو "ما عندك حساب؟ إنشاء حساب"
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    // Wrap بدل Row: لو الشاشة ضيقة ينزل الرابط لسطر ثاني بدل Overflow
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: TextStyle(color: c.body, fontSize: 14)),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// زر العين لإظهار/إخفاء كلمة المرور
class PasswordVisibilityButton extends StatelessWidget {
  const PasswordVisibilityButton({
    super.key,
    required this.isHidden,
    required this.onPressed,
  });

  final bool isHidden;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return IconButton(
      tooltip: isHidden ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
      icon: Icon(
        isHidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: c.body,
      ),
      onPressed: onPressed,
    );
  }
}

/// دوال التحقق (Validation) المشتركة
class AuthValidators {
  AuthValidators._();

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'الاسم مطلوب';
    if (value.trim().length < 2) return 'الاسم قصير جدًا';
    return null;
  }

  /// رقم جوال سعودي: 10 أرقام ويبدأ بـ 05
  static String? saudiPhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'رقم الجوال مطلوب';
    if (!RegExp(r'^05\d{8}$').hasMatch(phone)) {
      return 'رقم الجوال لازم يبدأ بـ 05 ويتكون من 10 أرقام';
    }
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'البريد الإلكتروني مطلوب';
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email)) {
      return 'صيغة البريد غير صحيحة، مثال: name@example.com';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'كلمة المرور مطلوبة';
    if (value.length < 8) return 'كلمة المرور لازم تكون ٨ أحرف على الأقل';
    return null;
  }
}

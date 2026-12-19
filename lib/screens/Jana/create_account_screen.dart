import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_theme.dart';
import '../../routes.dart';
import 'auth_widgets.dart';
import 'jana_palette.dart';

/// Create Account Screen (Jana)
/// نموذج إنشاء حساب فيه 4 حقول + موافقة على استخدام الموقع لميزة SOS.
/// إنشاء الحساب هنا محاكاة (Mock) فقط: ما فيه Backend ولا Firebase.
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  // المفتاح اللي نوصل فيه للـ Form عشان نسوي validate()
  final _formKey = GlobalKey<FormState>();

  // Controllers: نقرأ منها النص اللي كتبه المستخدم
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _passwordHidden = true; // obscureText
  bool _isLoading = false; // وقت محاكاة إنشاء الحساب

  // قبل أول محاولة ما نعرض أخطاء، وبعدها نتحقق مع كل كتابة
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    // نتخلص من الـ controllers عشان ما يصير memory leak
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // يقفل الكيبورد
    FocusScope.of(context).unfocus();

    // validate() يشغّل validator حق كل حقل (ومنها الموافقة)
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    // ===== Mock: نحاكي طلب للسيرفر ياخذ ثانية =====
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return; // لو المستخدم طلع من الشاشة قبل ما نخلص

    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم إنشاء الحساب بنجاح، أهلًا ${_nameController.text.trim()} 👋',
        ),
        backgroundColor: AppColors.secondary,
      ),
    );

    // بعد إنشاء الحساب نروح لتوصيل القفاز (حسب مسار التطبيق)
    // pushNamedAndRemoveUntil: يمسح الشاشات اللي قبل، فزر الرجوع ما يرجع للتسجيل
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.connectGlove,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Column(
          children: [
            const AuthHeader(
              title: 'إنشاء حساب',
              subtitle: 'حساب واحد يحفظ إعداداتك وبيانات المرافق، وترجع لها لو غيّرت جوالك.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidate,
                child: Column(
                  children: [
                    // 1) الاسم
                    AuthTextField(
                      label: 'الاسم',
                      hint: 'اكتب اسمك',
                      icon: Icons.person_outline,
                      controller: _nameController,
                      validator: AuthValidators.name,
                      keyboardType: TextInputType.name,
                    ),
                    const SizedBox(height: 18),

                    // 2) رقم الجوال
                    AuthTextField(
                      label: 'رقم الجوال',
                      hint: '05XXXXXXXX',
                      icon: Icons.phone_iphone,
                      controller: _phoneController,
                      validator: AuthValidators.saudiPhone,
                      helperText: 'يظهر في رسالة الطوارئ',
                      keyboardType: TextInputType.phone,
                      ltrInput: true,
                      // أرقام فقط وبحد أقصى 10
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // 3) البريد الإلكتروني
                    AuthTextField(
                      label: 'البريد الإلكتروني',
                      hint: 'name@example.com',
                      icon: Icons.mail_outline,
                      controller: _emailController,
                      validator: AuthValidators.email,
                      keyboardType: TextInputType.emailAddress,
                      ltrInput: true,
                    ),
                    const SizedBox(height: 18),

                    // 4) كلمة المرور + زر إظهار/إخفاء
                    AuthTextField(
                      label: 'كلمة المرور',
                      hint: '٨ أحرف على الأقل',
                      icon: Icons.lock_outline,
                      controller: _passwordController,
                      validator: AuthValidators.password,
                      obscureText: _passwordHidden,
                      ltrInput: true,
                      textInputAction: TextInputAction.done,
                      suffix: PasswordVisibilityButton(
                        isHidden: _passwordHidden,
                        onPressed: () =>
                            setState(() => _passwordHidden = !_passwordHidden),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 5) الموافقة على استخدام الموقع لميزة SOS
                    const _LocationConsentField(),
                    const SizedBox(height: 28),

                    AuthPrimaryButton(
                      label: 'إنشاء الحساب',
                      isLoading: _isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 8),
                    AuthSwitchLink(
                      question: 'عندك حساب؟',
                      action: 'سجّل دخول',
                      // pushReplacementNamed: نستبدل شاشة التسجيل بالدخول
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.login,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// بطاقة الموافقة كـ `FormField<bool>`
/// عشان تدخل في validate() حق الـ Form مثل باقي الحقول.
class _LocationConsentField extends StatelessWidget {
  const _LocationConsentField();

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return FormField<bool>(
      initialValue: false,
      validator: (accepted) => accepted == true
          ? null
          : 'لازم توافق على استخدام موقعك لتنبيه الطوارئ عشان تكمل',
      builder: (field) {
        final accepted = field.value ?? false;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              color: c.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: field.hasError ? AppColors.sos : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                // didChange: يغيّر قيمة الحقل ويعيد بناءه
                onTap: () => field.didChange(!accepted),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'أوافق على سياسة الخصوصية: موقعي يُستخدم فقط عند إرسال تنبيه الطوارئ.',
                          style: TextStyle(
                            color: c.title,
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Checkbox دائري مثل Figma
                      Checkbox(
                        value: accepted,
                        onChanged: (value) => field.didChange(value),
                        shape: const CircleBorder(),
                        activeColor: AppColors.primary,
                        checkColor: AppColors.background,
                        side: BorderSide(color: c.body, width: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, top: 6),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(color: AppColors.sos, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }
}

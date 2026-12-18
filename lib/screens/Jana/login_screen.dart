import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../routes.dart';
import 'auth_widgets.dart';

/// Log In Screen (Jana)
/// تسجيل دخول بالبريد وكلمة المرور.
/// المصادقة هنا محاكاة (Mock Authentication): أي بيانات صيغتها صحيحة
/// تنقبل، وما فيه أي اتصال بسيرفر أو حسابات حقيقية.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _passwordHidden = true;
  bool _isLoading = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    // ===== Mock Authentication: نحاكي التحقق من السيرفر =====
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم تسجيل الدخول بنجاح'),
        backgroundColor: AppColors.secondary,
      ),
    );

    // pushReplacementNamed: نستبدل شاشة الدخول بالرئيسية،
    // فزر الرجوع ما يرجّع المستخدم لشاشة الدخول مباشرة
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Column(
          children: [
            const AuthHeader(title: 'تسجيل الدخول'),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 56, 24, 16),
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidate,
                child: Column(
                  children: [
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
                    const SizedBox(height: 28),
                    AuthPrimaryButton(
                      label: 'تسجيل الدخول',
                      isLoading: _isLoading,
                      onPressed: _login,
                    ),
                    const SizedBox(height: 8),
                    AuthSwitchLink(
                      question: 'ما عندك حساب؟',
                      action: 'إنشاء حساب',
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.createAccount,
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

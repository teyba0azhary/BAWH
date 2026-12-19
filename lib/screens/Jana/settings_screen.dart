import 'package:flutter/material.dart';

import '../../app_theme.dart';
import 'jana_palette.dart';
import '../../routes.dart';
import 'settings_controller.dart';

/// Settings Screen (Jana)
/// المظهر + نطق الكلمات + مدة الاستماع + روابط القفاز والمرافق.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    final settings = SettingsController.instance;

    return Scaffold(
      body: SafeArea(
        // ListenableBuilder: يعيد بناء الشاشة كل ما تغيرت الإعدادات
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                const _SettingsHeader(),
                const SizedBox(height: 24),

                // ===== المظهر =====
                const _SectionTitle('المظهر'),
                _Card(
                  padding: const EdgeInsets.all(8),
                  child: _ThemeSelector(
                    selected: settings.themeMode,
                    onChanged: settings.setThemeMode,
                  ),
                ),
                const SizedBox(height: 24),

                // ===== الصوت =====
                const _SectionTitle('الصوت'),
                _Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          'نطق الكلمات',
                          style: TextStyle(
                            color: c.title,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'تحويل الإشارة إلى صوت',
                          style: TextStyle(color: c.body, fontSize: 12),
                        ),
                        value: settings.speakWords,
                        onChanged: settings.setSpeakWords,
                        activeThumbColor: AppColors.background,
                        activeTrackColor: AppColors.primary,
                      ),
                      Divider(height: 1, color: c.divider),
                      ListTile(
                        // لغة النطق: خيار واحد مدعوم حاليًا
                        enabled: settings.speakWords,
                        title: Text(
                          'لغة النطق',
                          style: TextStyle(
                            color: c.title,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: Text(
                          'العربية (السعودية)',
                          style: TextStyle(color: c.body, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ===== الاستماع =====
                const _SectionTitle('الاستماع'),
                _Card(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'إيقاف الاستماع بعد الصمت',
                              style: TextStyle(
                                color: c.title,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            _secondsLabel(settings.silenceTimeoutSeconds),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      // Slider: من 5 إلى 30 ثانية، كل خطوة 5 ثواني
                      Slider(
                        value: settings.silenceTimeoutSeconds.toDouble(),
                        min: 5,
                        max: 30,
                        divisions: 5,
                        label: _secondsLabel(settings.silenceTimeoutSeconds),
                        activeColor: AppColors.primary,
                        inactiveColor: c.divider,
                        onChanged: (value) =>
                            settings.setSilenceTimeout(value.round()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ===== القفاز والطوارئ =====
                const _SectionTitle('القفاز والطوارئ'),
                _Card(
                  child: Column(
                    children: [
                      _NavTile(
                        icon: Icons.back_hand_outlined,
                        title: 'إعادة ضبط القفاز',
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.calibration),
                      ),
                      Divider(height: 1, color: c.divider),
                      _NavTile(
                        icon: Icons.contact_emergency_outlined,
                        title: 'بيانات المرافق',
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.savedCaregivers,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// يحوّل 10 إلى "١٠ ثوانٍ" بالأرقام العربية مثل Figma
  static String _secondsLabel(int seconds) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    final digits = seconds
        .toString()
        .split('')
        .map((d) => arabicDigits[int.parse(d)])
        .join();
    return '$digits ثوانٍ';
  }
}

/// العنوان + زر الرجوع (مربع بزوايا دائرية)
class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader();

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return Row(
      children: [
        Material(
          color: c.card,
          borderRadius: BorderRadius.circular(14),
          child: IconButton(
            tooltip: 'رجوع',
            icon: Icon(Icons.arrow_back, color: c.title),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            'الإعدادات',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: c.title,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// عنوان القسم الصغير فوق كل بطاقة
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          color: c.body,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// بطاقة داكنة بزوايا دائرية
class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    // Material بدل Container: عشان تأثير الضغط (ripple) حق ListTile يبان
    // clipBehavior: يقص المحتوى على الزوايا الدائرية
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// اختيار المظهر: داكن / فاتح / تلقائي (مثل Figma)
class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector({required this.selected, required this.onChanged});

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _option(context, ThemeMode.dark, 'داكن', Icons.dark_mode_outlined),
        _option(context, ThemeMode.light, 'فاتح', Icons.light_mode_outlined),
        _option(context, ThemeMode.system, 'تلقائي', Icons.smartphone),
      ],
    );
  }

  Widget _option(
    BuildContext context,
    ThemeMode mode,
    String label,
    IconData icon,
  ) {
    final c = JanaPalette.of(context);
    final isSelected = mode == selected;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(mode),
        // AnimatedContainer: الخلفية الفيروزية تنتقل بنعومة
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          // FittedBox: لو الشاشة ضيقة يصغّر المحتوى بدل Overflow
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected ? AppColors.background : c.title,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? AppColors.background : c.title,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// سطر ينقل لشاشة ثانية (فيه سهم)
class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: TextStyle(color: c.title, fontWeight: FontWeight.bold),
      ),
      // chevron_right ينعكس في RTL فيأشر لليسار مثل Figma
      trailing: Icon(Icons.chevron_right, color: c.body),
      onTap: onTap,
    );
  }
}

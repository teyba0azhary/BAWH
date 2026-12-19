import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../routes.dart';

const heading = TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.bold,
  color: Colors.white,
);
const hint = TextStyle(fontSize: 14, height: 1.65, color: AppColors.text);
const gap = SizedBox(height: 16);

class ScreenHeader extends StatelessWidget {
  const ScreenHeader(this.title, {super.key, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton.filled(
        tooltip: 'رجوع',
        onPressed: () {
          final nav = Navigator.of(context);
          if (nav.canPop()) {
            nav.maybePop();
          } else {
            nav.pushReplacementNamed(AppRoutes.home);
          }
        },
        style: IconButton.styleFrom(
          backgroundColor: AppColors.card,
          foregroundColor: Colors.white,
          fixedSize: const Size.square(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(title, style: heading.copyWith(fontSize: 23))),
      ?action,
    ],
  );
}

class CaregiverPage extends StatelessWidget {
  const CaregiverPage({
    super.key,
    required this.title,
    required this.intro,
    required this.children,
  });
  final String title, intro;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : const _Bar(),
    body: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              ScreenHeader(title),
              const SizedBox(height: 28),
              Text(intro, style: hint),
              gap,
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label,
    this.onTap, {
    super.key,
    this.icon,
    this.secondary = false,
  });
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool secondary;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(55),
      backgroundColor: secondary ? AppColors.card : AppColors.primary,
      foregroundColor: secondary ? AppColors.primary : AppColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: heading,
    ),
    icon: icon == null ? null : Icon(icon),
    label: Text(label, textAlign: TextAlign.center),
  );
}

class _Bar extends StatelessWidget {
  const _Bar();

  @override
  Widget build(BuildContext context) {
    void open(String route) {
      FocusScope.of(context).unfocus();
      Navigator.pushNamed(context, route);
    }

    Widget tab(IconData icon, String label, String route) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => open(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 21, color: AppColors.text),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 550),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              tab(Icons.grid_view_rounded, 'الرئيسية', AppRoutes.home),
              tab(Icons.back_hand_outlined, 'الترجمة', AppRoutes.translation),
              Transform.translate(
                offset: const Offset(0, -18),
                child: Material(
                  shape: const CircleBorder(),
                  elevation: 6,
                  color: AppColors.sos,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => open(AppRoutes.sos),
                    child: const SizedBox.square(
                      dimension: 62,
                      child: Center(
                        child: FittedBox(child: Text('SOS', style: heading)),
                      ),
                    ),
                  ),
                ),
              ),
              tab(Icons.hearing, 'الاستماع', AppRoutes.listening),
              tab(Icons.home_outlined, 'المنزل', AppRoutes.homeControl),
            ],
          ),
        ),
      ),
    );
  }
}

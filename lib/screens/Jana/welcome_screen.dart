import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app_theme.dart';
import 'jana_palette.dart';
import '../../routes.dart';

/// Welcome Screen (Jana)
/// تبدأ بأنيميشن Splash (إطارات Figma من 01 إلى 05)، وبعدها
/// تجمع إطارين من Figma في شاشة واحدة:
///   06_Welcome  : الشعار + الرسالة الترحيبية + زر "ابدأ الآن"
///   07_log in   : الشعار + زر "تسجيل الدخول" + زر "إنشاء حساب"
/// الضغط على "ابدأ الآن" يبدّل المحتوى من الأول إلى الثاني.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  // false = إطار الترحيب (06) ، true = إطار اختيار الدخول (07)
  bool _showAuthButtons = false;

  // false = الـ Splash لسا يشتغل ، true = خلص ونعرض الترحيب
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    // AnimatedSwitcher: لما يخلص الـ Splash يختفي تدريجيًا وتظهر الترحيب
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      child: _splashDone
          ? _buildWelcome(context)
          : _SplashIntro(onFinished: () => setState(() => _splashDone = true)),
    );
  }

  /// محتوى الترحيب (إطار 06 و 07)
  Widget _buildWelcome(BuildContext context) {
    // PopScope: زر الرجوع في إطار 07 يرجع لإطار 06 بدل ما يقفل التطبيق
    return PopScope(
      canPop: !_showAuthButtons,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) setState(() => _showAuthButtons = false);
      },
      child: Scaffold(
        body: Stack(
          children: [
            // ===== الدوائر الزخرفية في الخلفية (حسب Figma) =====
            Positioned(
              top: -110,
              right: -90,
              child: const _DecorCircle(size: 230),
            ),
            Positioned(
              bottom: -110,
              left: -120,
              child: const _DecorCircle(size: 260),
            ),

            // ===== المحتوى =====
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // ScrollView + minHeight: يمنع RenderFlex Overflow في الجوالات الصغيرة
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            children: [
                              const Spacer(flex: 3),
                              const _BawhLogo(),
                              const SizedBox(height: 40),

                              // AnimatedSwitcher: انتقال ناعم بين الإطارين
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 350),
                                child: _showAuthButtons
                                    ? _buildAuthButtons(context)
                                    : _buildIntro(),
                              ),
                              const Spacer(flex: 4),

                              // زر "ابدأ الآن" أسفل الشاشة يظهر في إطار 06 فقط
                              if (!_showAuthButtons)
                                _filledButton(
                                  label: 'ابدأ الآن',
                                  onPressed: () {
                                    // setState يعيد بناء الشاشة بالقيمة الجديدة
                                    setState(() => _showAuthButtons = true);
                                  },
                                ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// إطار 06: النص الترحيبي (زر "ابدأ الآن" موجود أسفل الشاشة)
  Widget _buildIntro() {
    final c = JanaPalette.of(context);
    return Column(
      key: const ValueKey('intro'),
      children: [
        Text(
          'أبعد من الكلمات',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: c.title,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'تواصل بحرية، عبّر بثقة، وعِش باستقلالية أكبر مع بَوْح.',
          textAlign: TextAlign.center,
          style: TextStyle(color: c.body, fontSize: 15, height: 1.6),
        ),
        const SizedBox(height: 18),
        Container(
          width: 110,
          height: 2,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  /// إطار 07: زر "تسجيل الدخول" + زر "إنشاء حساب"
  Widget _buildAuthButtons(BuildContext context) {
    return Column(
      key: const ValueKey('auth'),
      children: [
        _filledButton(
          label: 'تسجيل الدخول',
          onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.createAccount),
            child: const Text(
              'إنشاء حساب',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  /// زر ممتلئ بلون primary (نفس ستايل أزرار Figma)
  Widget _filledButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 56,
      // Glow: ظل بلون primary حول الزر
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [_glow(blur: 22, alpha: 0.45)],
      ),
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

/// شعار بَوح: دائرة فيها يد + موجات صوت، تحتها اسم التطبيق
class _BawhLogo extends StatelessWidget {
  const _BawhLogo();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _LogoMark(),
        const SizedBox(height: 18),
        Text(
          'بَوْح',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 46,
            fontWeight: FontWeight.bold,
            height: 1.1,
            // Glow حول اسم التطبيق
            shadows: [_glow(blur: 20, alpha: 0.8)],
          ),
        ),
        const SizedBox(height: 6),
        const _BawhLatin(),
      ],
    );
  }
}

/// دائرة الشعار: يد + موجات صوت مع Glow
class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        // لون الخلفية داخل الدائرة عشان الـ Glow يطلع برا بس
        color: c.background,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2.5),
        // Glow حول دائرة الشعار
        boxShadow: [_glow(blur: 30, alpha: 0.5)],
      ),
      child: Row(
        // LTR هنا عشان الموجات تكون يسار واليد يمين مثل Figma
        textDirection: TextDirection.ltr,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.graphic_eq,
            color: AppColors.primary,
            size: 26,
            shadows: [_glow(blur: 12, alpha: 0.9)],
          ),
          Icon(
            Icons.back_hand_outlined,
            color: AppColors.primary,
            size: 38,
            shadows: [_glow(blur: 12, alpha: 0.9)],
          ),
        ],
      ),
    );
  }
}

/// كلمة BAWH بحروف متباعدة
class _BawhLatin extends StatelessWidget {
  const _BawhLatin();

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return Text(
      'BAWH',
      textDirection: TextDirection.ltr,
      style: TextStyle(color: c.body, fontSize: 14, letterSpacing: 6),
    );
  }
}

/// يرجّع ظل متوهج (Glow) بلون primary
/// blur: قد إيش ينتشر التوهج ، alpha: قوته (0 شفاف ← 1 كامل)
BoxShadow _glow({required double blur, required double alpha}) {
  return BoxShadow(
    color: AppColors.primary.withValues(alpha: alpha),
    blurRadius: blur,
  );
}

// =====================================================================
// Splash Animation (إطارات Figma: 01 Dot ← 02 Ripple ← 03 Wave ← 04 Logo ← 05 Brand)
// AnimationController واحد يتحرك من 0 إلى 1، وكل مرحلة تاخذ جزء من الوقت.
// =====================================================================
class _SplashIntro extends StatefulWidget {
  const _SplashIntro({required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<_SplashIntro> createState() => _SplashIntroState();
}

class _SplashIntroState extends State<_SplashIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    );
    // لما يوصل للنهاية نبلغ شاشة الترحيب
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onFinished();
    });
    _controller.forward();
  }

  @override
  void dispose() {
    // مهم: نوقف الـ controller عشان ما يصير memory leak
    _controller.dispose();
    super.dispose();
  }

  /// يحوّل قيمة الـ controller إلى تقدّم مرحلة معيّنة (0 → 1)
  double _progress(double start, double end) {
    return ((_controller.value - start) / (end - start)).clamp(0.0, 1.0);
  }

  /// شفافية مرحلة: تظهر تدريجيًا عند start وتختفي تدريجيًا عند end
  double _visible(double start, double end, {bool fadeOut = true}) {
    const fade = 0.04;
    final fadeIn = _progress(start, start + fade);
    if (!fadeOut) return fadeIn;
    final out = 1 - _progress(end - fade, end);
    return math.min(fadeIn, out);
  }

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final logoIn = Curves.easeOutBack.transform(_progress(0.58, 0.70));
          // SizedBox.expand: الـ Stack ياخذ الشاشة كاملة عشان المحتوى يكون في النص
          return SizedBox.expand(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // الدوائر الزخرفية تظهر مع الشعار (إطار 04)
                Positioned(
                  top: -110,
                  right: -90,
                  child: Opacity(
                    opacity: _visible(0.58, 1, fadeOut: false),
                    child: const _DecorCircle(size: 230),
                  ),
                ),
                Positioned(
                  bottom: -110,
                  left: -120,
                  child: Opacity(
                    opacity: _visible(0.58, 1, fadeOut: false),
                    child: const _DecorCircle(size: 260),
                  ),
                ),

                // 01: نقطة صغيرة تظهر في النص
                Opacity(
                  opacity: _visible(0.0, 0.20),
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [_glow(blur: 14, alpha: 0.9)],
                    ),
                  ),
                ),

                // 02: النقطة تكبر وتطلع منها دوائر (Ripple)
                Opacity(
                  opacity: _visible(0.18, 0.40),
                  child: CustomPaint(
                    size: const Size(220, 220),
                    painter: _RipplePainter(_progress(0.18, 0.40)),
                  ),
                ),

                // 03: موجة صوت تتحرك
                Opacity(
                  opacity: _visible(0.38, 0.60),
                  child: CustomPaint(
                    size: const Size(260, 90),
                    painter: _WavePainter(_progress(0.38, 0.60)),
                  ),
                ),

                // 04 + 05: الشعار، ثم الاسم والشعار النصي وشريط التحميل
                Opacity(
                  opacity: _visible(0.58, 1, fadeOut: false),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.scale(
                        scale: 0.7 + 0.3 * logoIn,
                        child: const _LogoMark(),
                      ),
                      const SizedBox(height: 24),
                      Opacity(
                        opacity: _visible(0.72, 1, fadeOut: false),
                        child: Column(
                          children: [
                            Text(
                              'بَوْح',
                              style: TextStyle(
                                color: c.title,
                                fontSize: 46,
                                fontWeight: FontWeight.bold,
                                height: 1.1,
                                shadows: [_glow(blur: 20, alpha: 0.6)],
                              ),
                            ),
                            const SizedBox(height: 6),
                            const _BawhLatin(),
                            const SizedBox(height: 14),
                            Text(
                              'نعطي الإشارة صوت',
                              style: TextStyle(color: c.body, fontSize: 14),
                            ),
                            const SizedBox(height: 22),
                            // شريط التحميل يمتلي من اليمين لليسار (RTL)
                            SizedBox(
                              width: 180,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: _progress(0.76, 0.98),
                                  minHeight: 4,
                                  color: AppColors.primary,
                                  backgroundColor: c.card,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// دائرة زخرفية بلون البطاقات (في الخلفية)
class _DecorCircle extends StatelessWidget {
  const _DecorCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = JanaPalette.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
    );
  }
}

/// يرسم إطار 02: نقطة في النص ودوائر تكبر وتختفي
class _RipplePainter extends CustomPainter {
  _RipplePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide / 2;

    // 3 دوائر، كل وحدة تبدأ متأخرة شوي عن اللي قبلها
    for (var i = 0; i < 3; i++) {
      final t = (progress * 1.6 - i * 0.3).clamp(0.0, 1.0);
      if (t == 0) continue;
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.primary.withValues(alpha: (1 - t) * 0.8);
      canvas.drawCircle(center, 22 + (maxRadius - 22) * t, ring);
    }

    // النقطة الأساسية تكبر من 7 إلى 22 مع Glow
    final coreRadius = 7 + 15 * Curves.easeOut.transform(progress);
    final glow = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(center, coreRadius + 6, glow);
    canvas.drawCircle(center, coreRadius, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(_RipplePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// يرسم إطار 03: موجة صوت (sine wave) تتحرك وتكبر في النص
class _WavePainter extends CustomPainter {
  _WavePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    // الموجة تكبر بسرعة في البداية
    final amplitude = (progress * 3).clamp(0.0, 1.0) * size.height * 0.42;
    final shift = progress * math.pi * 6; // الحركة الأفقية

    final path = Path();
    for (double x = 0; x <= size.width; x += 2) {
      final nx = x / size.width;
      // envelope: الموجة عالية في النص وتصغر عند الأطراف
      final envelope = math.pow(math.sin(math.pi * nx), 2).toDouble();
      final y =
          midY + envelope * amplitude * math.sin(nx * math.pi * 8 - shift);
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = AppColors.primary.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.primary;

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

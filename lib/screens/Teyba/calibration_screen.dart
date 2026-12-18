import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../routes.dart';
import 'connect_glove_screen.dart';

class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({super.key});

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  final Random _random = Random();
  final List<String> _fingers = const [
    'إبهام', 'سبابة', 'وسطى', 'بنصر', 'خنصر',
  ];

  List<double> _readings = List<double>.filled(5, 0.15);
  List<double>? _openPose;
  List<double>? _closedPose;
  Timer? _timer;
  int _step = 1;
  bool _complete = false;
  static const _border = Color(0xFF2A3656);
  static const _teal = Color(0xFF1F3B4D);

  @override
  void initState() {
    super.initState();
    if (GloveSession.connected) {
      _startReadings();
    }
  }

  void _startReadings() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (!mounted) return;
      setState(() {
        _readings = List<double>.generate(
          5,
          (_) => _step == 1
              ? 0.09 + _random.nextDouble() * 0.23
              : 0.68 + _random.nextDouble() * 0.27,
        );
      });
    });
  }

  void _savePose() {
    if (!GloveSession.connected || _complete) return;

    if (_step == 1) {
      setState(() {
        _openPose = List<double>.of(_readings);
        _step = 2;
        _readings = List<double>.filled(5, 0.76);
      });
    } else {
      _timer?.cancel();
      setState(() {
        _closedPose = List<double>.of(_readings);
        _complete = true;
        GloveSession.calibrated = true;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _go(String route) async {
    _timer?.cancel();
    await Navigator.pushNamed(context, route);
    if (!mounted) return;
    if (GloveSession.connected && !_complete) _startReadings();
    setState(() {});
  }

  Widget _panel(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  Widget _primaryButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  Widget _readingsPanel() {
    return _panel(
      Column(
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'قراءات الأصابع',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 17),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (index) {
              return Expanded(
                child: Column(
                  children: [
                    Text(
                      '${(_readings[index] * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 104,
                      width: 20,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: RotatedBox(
                          quarterTurns: 3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: _readings[index],
                              minHeight: 20,
                              backgroundColor: _border,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      _fingers[index],
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _poseCircle() {
    return Center(
      child: Container(
        width: 148,
        height: 148,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: _complete ? _teal : AppColors.card,
          shape: BoxShape.circle,
          border: Border.all(color: _border),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: _complete ? AppColors.primary : _teal,
            shape: BoxShape.circle,
          ),
          child: Icon(
            _complete
                ? Icons.check
                : _step == 1
                    ? Icons.pan_tool_outlined
                    : Icons.sports_mma,
            color: _complete ? AppColors.background : AppColors.primary,
            size: 80,
            semanticLabel: _complete
                ? 'اكتمل الضبط'
                : _step == 1
                    ? 'يد مفتوحة'
                    : 'يد مغلقة',
          ),
        ),
      ),
    );
  }

  Widget _summaryLine(String label, bool saved) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(saved ? Icons.check_circle : Icons.radio_button_unchecked,
              color: saved ? AppColors.primary : AppColors.text),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }

  Widget _summary() {
    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'ملخص الضبط',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 7),
          _summaryLine('تم حفظ وضع اليد المفتوحة', _openPose != null),
          _summaryLine('تم حفظ وضع اليد المغلقة', _closedPose != null),
          _summaryLine('تم حفظ إعدادات الضبط', GloveSession.calibrated),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String text, String route,
      {bool selected = false}) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _go(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 45,
                height: 29,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon,
                    size: 20,
                    color: selected ? AppColors.background : AppColors.text),
              ),
              const SizedBox(height: 3),
              Text(
                text,
                maxLines: 1,
                style: TextStyle(
                    fontSize: 10,
                    color: selected ? AppColors.primary : AppColors.text),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 4, 10, 10),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          _navItem(Icons.grid_view_rounded, 'الرئيسية', AppRoutes.home,
              selected: true),
          _navItem(Icons.pan_tool_outlined, 'الترجمة', AppRoutes.translation),
          Material(
            color: AppColors.sos,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _go(AppRoutes.sos),
              child: const SizedBox(
                width: 60,
                height: 60,
                child: Center(
                  child: Text(
                    'SOS',
                    style: TextStyle(
                        fontSize: 17,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
          _navItem(Icons.hearing, 'الاستماع', AppRoutes.listening),
          _navItem(Icons.home_outlined, 'المنزل', AppRoutes.homeControl),
        ],
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Row(
        children: [
          Material(
            color: AppColors.card,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'رجوع',
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_forward),
            ),
          ),
          const Expanded(
            child: Text('ضبط القفاز',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _messageWhenDisconnected() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bluetooth_disabled,
                size: 76, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text('القفاز غير متصل',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text(
              'اربط القفاز أولاً حتى تتمكن من إجراء الضبط.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.text),
            ),
            const SizedBox(height: 24),
            _primaryButton('ربط القفاز', () => _go(AppRoutes.connectGlove)),
          ],
        ),
      ),
    );
  }

  Widget _calibrationContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: _complete ? 1.0 : _step == 1 ? 0.5 : 0.75,
              minHeight: 7,
              color: AppColors.primary,
              backgroundColor: _border,
            ),
          ),
          const SizedBox(height: 9),
          if (!_complete)
            Text(
              'الخطوة $_step من ٢',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.primary, fontSize: 13),
            ),
          const SizedBox(height: 12),
          _poseCircle(),
          const SizedBox(height: 15),
          Text(
            _complete
                ? 'تم ضبط القفاز بنجاح'
                : _step == 1
                    ? 'افرد أصابع يدك'
                    : 'أغلق أصابع يدك',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            _complete
                ? 'قفازك جاهز للاستخدام'
                : _step == 1
                    ? 'ابق يدك مفتوحة وثابتة أثناء الضبط'
                    : 'ابق يدك مغلقة وثابتة أثناء الضبط',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.text, fontSize: 14),
          ),
          const SizedBox(height: 24),
          if (_complete) _summary() else _readingsPanel(),
          if (!_complete) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: _teal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'الضبط يساعد على دقة قراءات الحساسات',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.primary, fontSize: 13),
              ),
            ),
          ],
          const SizedBox(height: 17),
          const Text(
            'وضع المحاكاة • القراءات وإعدادات الضبط مؤقتة',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.text),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final connected = GloveSession.connected;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                _header(),
                Expanded(
                  child: connected
                      ? _calibrationContent()
                      : _messageWhenDisconnected(),
                ),
                if (connected)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: _complete
                        ? _primaryButton('ابدأ الترجمة',
                            () => _go(AppRoutes.translation))
                        : _primaryButton(
                            _step == 1
                                ? 'حفظ وضع اليد المفتوحة'
                                : 'حفظ وضع اليد المغلقة',
                            _savePose,
                          ),
                  ),
                _bottomBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

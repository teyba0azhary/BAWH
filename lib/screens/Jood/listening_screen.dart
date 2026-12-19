import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../routes.dart';

enum _ListeningState { ready, listening, result, noSpeech, error }

enum _ListeningScenario { normal, noSpeech, error }

class ListeningScreen extends StatefulWidget {
  const ListeningScreen({super.key, this.timeoutSeconds = 10})
    : assert(timeoutSeconds > 0);

  // A future Settings integration can supply this value.
  final int timeoutSeconds;

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  static const _samples = <String>[
    'مرحبًا، كيف يمكنني مساعدتك اليوم؟',
    'هل تحتاج إلى الماء؟',
    'أهلًا وسهلًا.',
  ];

  _ListeningState _state = _ListeningState.ready;
  _ListeningScenario _scenario = _ListeningScenario.normal;
  Timer? _timer;
  String _transcript = '';
  String _sample = '';
  int _nextSample = 0;
  int _elapsed = 0;
  bool _timedOut = false;

  bool get _isListening => _state == _ListeningState.listening;

  // Simulation only: this does not access or record the microphone.
  void _startListening() {
    if (_isListening) return;
    _timer?.cancel();
    setState(() {
      _state = _ListeningState.listening;
      _transcript = '';
      _elapsed = 0;
      _timedOut = false;
      if (_scenario == _ListeningScenario.normal) {
        _sample = _samples[_nextSample];
        _nextSample = (_nextSample + 1) % _samples.length;
      }
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isListening) {
        timer.cancel();
        return;
      }
      final elapsed = _elapsed + 1;
      if (_scenario == _ListeningScenario.error && elapsed >= 2) {
        _finishListening(error: true);
        return;
      }
      setState(() {
        _elapsed = elapsed;
        if (_scenario == _ListeningScenario.normal) {
          if (elapsed >= 5) {
            _transcript = _sample;
          } else if (elapsed >= 2) {
            final words = _sample.split(' ');
            _transcript = '${words.take(2).join(' ')}…';
          }
        }
      });
      if (elapsed >= widget.timeoutSeconds) {
        _finishListening(timedOut: true);
      }
    });
  }

  void _finishListening({bool timedOut = false, bool error = false}) {
    if (!_isListening) return;
    _timer?.cancel();
    _timer = null;
    setState(() {
      _timedOut = timedOut;
      if (error) {
        _state = _ListeningState.error;
        _transcript = '';
      } else if (_transcript.isEmpty) {
        _state = _ListeningState.noSpeech;
      } else {
        _state = _ListeningState.result;
      }
    });
  }

  void _clearText() {
    _timer?.cancel();
    _timer = null;
    setState(() {
      _state = _ListeningState.ready;
      _transcript = '';
      _elapsed = 0;
      _timedOut = false;
    });
  }

  void _navigate(String route) {
    if (route == AppRoutes.listening) return;
    if (_isListening) _finishListening();
    if (route == AppRoutes.sos) {
      Navigator.pushNamed(context, route);
    } else {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _title => switch (_state) {
    _ListeningState.ready => 'جاهز للاستماع',
    _ListeningState.listening => 'جارٍ الاستماع…',
    _ListeningState.result => 'تم تحويل الكلام',
    _ListeningState.noSpeech => 'لم يتم التقاط كلام',
    _ListeningState.error => 'تعذّر تحويل الكلام',
  };

  String get _subtitle => switch (_state) {
    _ListeningState.ready => 'حوّل كلام الطرف الآخر إلى نص مكتوب',
    _ListeningState.listening => 'جارٍ عرض نص عربي تجريبي',
    _ListeningState.result => 'يمكنك الآن قراءة النص التجريبي',
    _ListeningState.noSpeech => 'حاول الاستماع من جديد',
    _ListeningState.error => 'حدث خطأ تجريبي، حاول مرة أخرى',
  };

  String get _buttonText => switch (_state) {
    _ListeningState.ready => 'ابدأ الاستماع',
    _ListeningState.listening => 'إيقاف الاستماع',
    _ => 'استماع من جديد',
  };

  String get _scenarioLabel => switch (_scenario) {
    _ListeningScenario.normal => 'نص تجريبي',
    _ListeningScenario.noSpeech => 'بدون كلام',
    _ListeningScenario.error => 'خطأ تجريبي',
  };

  IconData get _statusIcon => switch (_state) {
    _ListeningState.ready || _ListeningState.listening => Icons.mic_none_rounded,
    _ListeningState.result => Icons.check_rounded,
    _ListeningState.noSpeech => Icons.mic_off_outlined,
    _ListeningState.error => Icons.error_outline_rounded,
  };

  String get _statusText => switch (_state) {
    _ListeningState.ready => 'النظام المقترح يتطلب اتصالًا بالإنترنت',
    _ListeningState.listening =>
      'محاكاة الاستماع • متبقي ${widget.timeoutSeconds - _elapsed} ث',
    _ListeningState.result => _timedOut
        ? 'تم تحويل النص • انتهت مدة الاستماع'
        : 'تم تحويل الكلام إلى نص تجريبي',
    _ListeningState.noSpeech => _timedOut
        ? 'انتهت مدة الاستماع بدون كلام'
        : 'لا يوجد نص لعرضه',
    _ListeningState.error => 'فشل التحويل التجريبي',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.all(7),
          child: IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: AppColors.card,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.maybePop(context),
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
        ),
        title: const Text(
          'الاستماع',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 26).clamp(0.0, double.infinity).toDouble(),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildListeningHeader(),
                    const SizedBox(height: 16),
                    _buildTranscript(),
                    const SizedBox(height: 16),
                    _buildControls(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: _ListeningNavigation(onNavigate: _navigate),
    );
  }

  Widget _buildListeningHeader() {
    final accent = _state == _ListeningState.error
        ? AppColors.sos
        : AppColors.primary;
    return Column(
      children: [
        Container(
          width: 126,
          height: 126,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent.withAlpha(55),
            border: _isListening ? Border.all(color: accent.withAlpha(140)) : null,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            child: Icon(_statusIcon, size: 59, color: AppColors.background),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          _subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.text, fontSize: 14),
        ),
        const SizedBox(height: 9),
        SizedBox(
          height: 32,
          width: 150,
          child: _isListening
              ? const CustomPaint(painter: _WavePainter())
              : const Center(
                  child: SizedBox(
                    width: 95,
                    child: Divider(color: AppColors.secondary),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildTranscript() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'النص المحوّل',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ),
              PopupMenuButton<_ListeningScenario>(
                enabled: !_isListening,
                tooltip: 'اختيار حالة المحاكاة للاختبار',
                initialValue: _scenario,
                icon: const Icon(Icons.more_horiz, color: AppColors.text),
                onSelected: (value) => setState(() => _scenario = value),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: _ListeningScenario.normal, child: Text('نص تجريبي')),
                  PopupMenuItem(value: _ListeningScenario.noSpeech, child: Text('بدون كلام')),
                  PopupMenuItem(value: _ListeningScenario.error, child: Text('خطأ تجريبي')),
                ],
              ),
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.background,
                  foregroundColor: AppColors.text,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                ),
                onPressed: _clearText,
                child: const Text('مسح'),
              ),
            ],
          ),
          const Divider(color: AppColors.secondary, height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 132),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _transcript.isEmpty ? 'سيظهر الكلام هنا…' : _transcript,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _transcript.isEmpty ? AppColors.text : Colors.white,
                      fontSize: _transcript.isEmpty ? 16 : 22,
                      height: 1.6,
                    ),
                  ),
                  if (_isListening || _state == _ListeningState.result) ...[
                    const SizedBox(height: 10),
                    Text(
                      _isListening ? 'جارٍ تحويل الكلام إلى نص (محاكاة)' : 'نهاية الاستماع',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _isListening ? AppColors.primary : AppColors.text,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(45),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            children: [
              Text(
                _statusText,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 3),
              Text(
                'محاكاة فقط • $_scenarioLabel',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.text, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.background,
            minimumSize: const Size(0, 52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: _isListening ? () => _finishListening() : _startListening,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isListening) ...[
                const Icon(Icons.stop_rounded, size: 21),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  _buttonText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Decorative waveform, not a measurement of real audio.
class _WavePainter extends CustomPainter {
  const _WavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width;
    final y = size.height;
    final path = Path()
      ..moveTo(0, y * .5)
      ..lineTo(x * .15, y * .5)
      ..lineTo(x * .22, y * .30)
      ..lineTo(x * .29, y * .75)
      ..lineTo(x * .40, y * .08)
      ..lineTo(x * .49, y * .92)
      ..lineTo(x * .57, y * .32)
      ..lineTo(x * .65, y * .65)
      ..lineTo(x * .73, y * .5)
      ..lineTo(x, y * .5);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => false;
}

// Temporary local navigation until the team's shared widget is available.
class _ListeningNavigation extends StatelessWidget {
  const _ListeningNavigation({required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 13, 12, 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.secondary.withAlpha(100)),
          ),
          child: Row(
            children: [
              _tab('الرئيسية', Icons.grid_view_rounded, AppRoutes.home),
              _tab('الترجمة', Icons.back_hand_outlined, AppRoutes.translation),
              Expanded(
                child: Transform.translate(
                  offset: const Offset(0, -12),
                  child: Center(
                    heightFactor:1,
                    child: Semantics(
                      button: true,
                      label: 'الطوارئ',
                      child: Material(
                        color: AppColors.sos,
                        shape: const CircleBorder(),
                        elevation: 4,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => onNavigate(AppRoutes.sos),
                          child: const SizedBox(
                            width: 54,
                            height: 54,
                            child: Center(child: Text('SOS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _tab('الاستماع', Icons.hearing_outlined, AppRoutes.listening),
              _tab('المنزل', Icons.home_outlined, AppRoutes.homeControl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(String label, IconData icon, String route) {
    final selected = route == AppRoutes.listening;
    final color = selected ? AppColors.background : AppColors.text;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Material(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onNavigate(route),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: color, size: 21),
                    const SizedBox(height: 4),
                    Text(label, textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 11)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

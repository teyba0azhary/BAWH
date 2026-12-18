import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../app_theme.dart';
import '../../data/mock_data.dart';
import '../../models/gesture.dart';
import '../../routes.dart';
import 'connect_glove_screen.dart';
import 'home_screen.dart';

class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  final FlutterTts _tts = FlutterTts();
  final Random _random = Random();
  final List<String> _session = <String>[];
  List<double> _readings = [0.25, 0.73, 0.58, 0.65, 0.31];
  int _attempts = 0;
  bool _notRecognized = false;
  bool _autoSpeak = false;
  bool _requestingSpeech = false;
  static const _border = Color(0xFF2A3656);
  static const _teal = Color(0xFF1F3B4D);

  bool get _ready => GloveSession.connected && GloveSession.calibrated;
  String get _translatedText => _session.join(' ');

  List<Gesture> get _supported => MockData.gestures
      .where((gesture) => gesture.category == GestureCategory.communication)
      .toList();

  @override
  void initState() {
    super.initState();
    _tts.setErrorHandler((message) {
      if (mounted) {
        _showMessage('تعذّر تشغيل الصوت. تحقق من توفر صوت عربي على الجهاز.');
      }
    });
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _speak(String text) async {
    if (text.trim().isEmpty || _requestingSpeech) return;
    _requestingSpeech = true;
    try {
      await _tts.stop();
      final dynamic langs = await _tts.getLanguages;
      final arabicLanguages = langs is List
          ? langs.whereType<String>()
              .where((locale) => locale.toLowerCase().startsWith('ar'))
              .toList()
          : <String>[];
      String? language;
      if (arabicLanguages.contains('ar-SA')) {
        language = 'ar-SA';
      } else if (arabicLanguages.isNotEmpty) {
        language = arabicLanguages.first;
      } else if (await _tts.isLanguageAvailable('ar-SA') == true) {
        language = 'ar-SA';
      }
      if (language == null) {
        _showMessage('لا يتوفر صوت عربي على هذا الجهاز. النص ما زال متاحًا.');
        return;
      }
      if (!mounted) return;
      await _tts.setLanguage(language);
      await _tts.setSpeechRate(0.45);
      if (!mounted) return;
      await _tts.speak(text);
    } catch (_) {
      _showMessage('تعذّر تشغيل الصوت. تأكد من تفعيل خدمة النطق.');
    } finally {
      _requestingSpeech = false;
    }
  }

  Future<void> _simulate({bool retry = false}) async {
    if (!_ready) {
      _showMessage('اربط القفاز واضبطه أولاً.');
      return;
    }
    final gestures = _supported;
    if (gestures.isEmpty) {
      _showMessage('لا توجد إشارات تجريبية متاحة.');
      return;
    }

    String? word;
    setState(() {
      _attempts++;
      _readings = List<double>.generate(
        5, (_) => 0.12 + _random.nextDouble() * 0.75,
      );
      // Demonstrate an unrecognized gesture every fourth attempt.
      // A retry produces a supported gesture so both states can be tested.
      _notRecognized = !retry && _attempts % 4 == 0;
      if (!_notRecognized) {
        word = gestures[_random.nextInt(gestures.length)].arabicText;
        _session.add(word!);
        if (_session.length > 8) _session.removeAt(0);
        BawhHistory.add(word!);
      }
    });
    if (_autoSpeak && word != null) await _speak(word!);
  }

  Future<void> _stopSpeech() async {
    try {
      await _tts.stop();
    } catch (_) {
      // No active speech or no speech engine available.
    }
  }

  Future<void> _clear() async {
    await _stopSpeech();
    if (!mounted) return;
    setState(() {
      _session.clear();
      _notRecognized = false;
      _attempts = 0;
    });
  }

  Future<void> _go(String route) async {
    await _stopSpeech();
    if (!mounted) return;
    await Navigator.pushNamed(context, route);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _stopSpeech();
    super.dispose();
  }

  Widget _panel(Widget child, {EdgeInsetsGeometry? padding}) {
    return Container(
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  Widget _header() {
    final connected = GloveSession.connected;
    return Row(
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
          child: Text('الترجمة',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            color: connected ? const Color(0xFFE8F2DC) : _border,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: connected
                        ? const Color(0xFF3D8B2F)
                        : AppColors.text),
              ),
              const SizedBox(width: 5),
              Text(
                connected ? 'القفاز متصل' : 'غير متصل',
                style: TextStyle(
                  fontSize: 11,
                  color: connected
                      ? const Color(0xFF2F5A1A)
                      : AppColors.text,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _button({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    bool primary = true,
  }) {
    return SizedBox(
      height: 48,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        style: FilledButton.styleFrom(
          backgroundColor:
              primary ? AppColors.primary : AppColors.secondary,
          foregroundColor:
              primary ? AppColors.background : Colors.white,
          disabledBackgroundColor: _border,
          disabledForegroundColor: AppColors.text,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
    );
  }

  Widget _resultCard() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 215),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 25),
      decoration: BoxDecoration(
        color: _notRecognized ? const Color(0xFFFFF1CF) : AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: _notRecognized
          ? const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_amber_rounded,
                    size: 35, color: Color(0xFF795412)),
                SizedBox(height: 10),
                Text('لم يتم التعرف على الإشارة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Color(0xFF795412),
                        fontSize: 23,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('حاول مرة أخرى ببطء',
                    style: TextStyle(color: Color(0xFF795412))),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('النص المترجم',
                    style: TextStyle(
                        color: AppColors.background,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),
                Text(
                  _translatedText.isEmpty
                      ? 'ستظهر الترجمة هنا'
                      : _translatedText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.background,
                    fontSize: _translatedText.isEmpty ? 23 : 34,
                    fontWeight: FontWeight.bold,
                    height: 1.4,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _sensorCard() {
    const fingers = ['إبهام', 'سبابة', 'وسطى', 'بنصر', 'خنصر'];
    return _panel(
      Column(
        children: [
          Row(
            children: [
              const Text('القفاز الآن',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _teal,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('IMU · ثابتة',
                    style: TextStyle(
                        color: AppColors.primary, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (index) {
              return Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 66,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: RotatedBox(
                          quarterTurns: 3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: _readings[index],
                              minHeight: 22,
                              backgroundColor: _border,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(fingers[index],
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.text)),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Future<void> _showSupported() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('الإشارات المدعومة',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close)),
                  ],
                ),
                const Text('نماذج الكلمات المتاحة في المحاكاة',
                    style: TextStyle(color: AppColors.text)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: [
                    for (final gesture in _supported)
                      Chip(
                        avatar: const Icon(Icons.pan_tool_outlined,
                            size: 17, color: AppColors.primary),
                        label: Text(gesture.arabicText),
                        backgroundColor: AppColors.background,
                      ),
                  ],
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _options() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.volume_up, color: AppColors.primary),
                    const Spacer(),
                    Switch(
                      value: _autoSpeak,
                      activeTrackColor: AppColors.primary,
                      onChanged: (value) =>
                          setState(() => _autoSpeak = value),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('النطق التلقائي',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('ينطق الكلمة أول ما نتعرف عليها',
                    style: TextStyle(color: AppColors.text, fontSize: 11)),
              ],
            ),
            padding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _showSupported,
            child: _panel(
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.format_list_bulleted,
                          color: AppColors.primary),
                      Spacer(),
                      Icon(Icons.chevron_left, color: AppColors.text),
                    ],
                  ),
                  SizedBox(height: 22),
                  Text('الإشارات المدعومة',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('عرض الكلمات',
                      style: TextStyle(color: AppColors.text, fontSize: 11)),
                ],
              ),
              padding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sessionChip(String word, bool latest) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: latest ? AppColors.primary : AppColors.card,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        word,
        style: TextStyle(
            fontSize: 12,
            color: latest ? AppColors.background : Colors.white),
      ),
    );
  }

  Widget _history() {
    final words = _session.reversed.take(5).toList();
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        const Text('هذه الجلسة:',
            style: TextStyle(color: AppColors.text, fontSize: 12)),
        if (words.isEmpty)
          const Text('—', style: TextStyle(color: AppColors.text))
        else
          for (int i = 0; i < words.length; i++)
            _sessionChip(words[i], i == 0),
      ],
    );
  }

  Widget _notReady() {
    return _panel(
      Column(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary, size: 32),
          const SizedBox(height: 10),
          Text(
            GloveSession.connected
                ? 'اضبط القفاز قبل الترجمة'
                : 'اربط القفاز أولاً',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 10),
          _button(
            label: GloveSession.connected ? 'ضبط القفاز' : 'ربط القفاز',
            icon: GloveSession.connected ? Icons.tune : Icons.bluetooth,
            onPressed: () => _go(GloveSession.connected
                ? AppRoutes.calibration
                : AppRoutes.connectGlove),
          ),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, String route,
      {bool selected = false}) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: selected ? null : () => _go(route),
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
              Text(label,
                  maxLines: 1,
                  style: TextStyle(
                      fontSize: 10,
                      color: selected ? AppColors.primary : AppColors.text)),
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
          _navItem(Icons.grid_view_rounded, 'الرئيسية', AppRoutes.home),
          _navItem(Icons.pan_tool_outlined, 'الترجمة', AppRoutes.translation,
              selected: true),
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
                  child: Text('SOS',
                      style: TextStyle(
                          fontSize: 17,
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                  child: _header(),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                    children: [
                      if (!_ready) ...[
                        _notReady(),
                        const SizedBox(height: 12),
                      ],
                      _resultCard(),
                      const SizedBox(height: 12),
                      if (_notRecognized)
                        _button(
                          label: 'إعادة المحاولة',
                          icon: Icons.refresh,
                          onPressed: _ready
                              ? () => _simulate(retry: true)
                              : null,
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: _button(
                                label: 'نطق الكلمة',
                                icon: Icons.volume_up_outlined,
                                onPressed: _session.isEmpty
                                    ? null
                                    : () => _speak(_translatedText),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _button(
                                  label: 'مسح',
                                  icon: Icons.delete_outline,
                                  onPressed:
                                      _session.isEmpty ? null : _clear,
                                  primary: false),
                            ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      _sensorCard(),
                      const SizedBox(height: 12),
                      _options(),
                      const SizedBox(height: 12),
                      _history(),
                      const SizedBox(height: 16),
                      _button(
                        label: 'محاكاة إشارة',
                        icon: Icons.pan_tool_outlined,
                        onPressed: _ready ? () => _simulate() : null,
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'وضع المحاكاة • لا تُستخدم قراءات جهاز فعلي',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.text, fontSize: 11),
                      ),
                    ],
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

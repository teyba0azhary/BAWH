import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../routes.dart';

// In-memory demonstration state, shared with the calibration and home screens.
class GloveSession {
  static bool connected = false;
  static bool calibrated = false;
  static const int demoBattery = 82;
}

enum _GloveStage { idle, searching, found, connecting, connected }

class ConnectGloveScreen extends StatefulWidget {
  const ConnectGloveScreen({super.key});

  @override
  State<ConnectGloveScreen> createState() => _ConnectGloveScreenState();
}

class _ConnectGloveScreenState extends State<ConnectGloveScreen> {
  late _GloveStage _stage = GloveSession.connected
      ? _GloveStage.connected
      : _GloveStage.idle;

  static const _border = Color(0xFF2A3656);
  static const _tealShade = Color(0xFF1F3B4D);

  bool get _busy =>
      _stage == _GloveStage.searching || _stage == _GloveStage.connecting;
  bool get _connected => _stage == _GloveStage.connected;

  Future<void> _search() async {
    if (_busy || _connected) return;
    setState(() => _stage = _GloveStage.searching);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _stage = _GloveStage.found);
  }

  Future<void> _connect() async {
    if (_stage != _GloveStage.found) return;
    setState(() => _stage = _GloveStage.connecting);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _stage = _GloveStage.connected;
      GloveSession.connected = true;
      GloveSession.calibrated = false;
    });
  }

  void _go(String route) {
    Navigator.pushNamed(context, route);
  }

  String get _connectionStatus {
    switch (_stage) {
      case _GloveStage.connected:
        return 'متصل';
      case _GloveStage.connecting:
        return 'جاري الربط';
      case _GloveStage.searching:
        return 'جاري البحث';
      case _GloveStage.idle:
      case _GloveStage.found:
        return 'غير متصل';
    }
  }

  Widget _panel(Widget child, {EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  Widget _primaryButton(String label, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          disabledBackgroundColor: AppColors.secondary,
          disabledForegroundColor: AppColors.text,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget _statusPanel() {
    return _panel(
      Row(
        children: [
          const Text('حالة الاتصال',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: _connected ? _tealShade : _border,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _connected
                        ? AppColors.primary
                        : AppColors.text,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  _connectionStatus,
                  style: TextStyle(
                    fontSize: 12,
                    color: _connected
                        ? AppColors.primary
                        : AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _devicePanel() {
    return _panel(
      Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: _tealShade,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bluetooth,
              size: 28,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BAWH Glove',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  _connected ? 'متصل بالبلوتوث' : 'القفاز الذكي',
                  style: TextStyle(
                    fontSize: 12,
                    color: _connected ? AppColors.primary : AppColors.text,
                  ),
                ),
              ],
            ),
          ),
          if (!_connected)
            FilledButton(
              onPressed: _busy ? null : _connect,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _stage == _GloveStage.connecting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('ربط',
                      style: TextStyle(fontWeight: FontWeight.bold)),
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
                    color: selected
                        ? AppColors.background
                        : AppColors.text),
              ),
              const SizedBox(height: 3),
              Text(label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10,
                    color: selected
                        ? AppColors.primary
                        : AppColors.text,
                  )),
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
                  child: Text('SOS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      )),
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
                        child: Text('ربط القفاز',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            )),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 148,
                            height: 148,
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _connected
                                  ? _tealShade
                                  : AppColors.card,
                              border: Border.all(color: _border),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _connected
                                    ? AppColors.primary
                                    : _tealShade,
                              ),
                              child: Center(
                                child: _busy
                                    ? const SizedBox(
                                        width: 44,
                                        height: 44,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 4,
                                          color: AppColors.primary,
                                        ),
                                      )
                                    : Icon(
                                        _connected
                                            ? Icons.check
                                            : Icons.bluetooth,
                                        size: 80,
                                        color: _connected
                                            ? AppColors.background
                                            : AppColors.primary,
                                      ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          _connected
                              ? 'تم ربط القفاز بنجاح'
                              : 'خلنا نربط قفازك',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _connected
                              ? 'قفازك متصل وجاهز للضبط'
                              : 'شغّل القفاز والبلوتوث للبدء',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.text),
                        ),
                        const SizedBox(height: 24),
                        _statusPanel(),
                        const SizedBox(height: 16),
                        if (_connected) ...[
                          _devicePanel(),
                          const SizedBox(height: 16),
                          _panel(
                            const Column(
                              children: [
                                Text('الخطوة التالية',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold)),
                                SizedBox(height: 5),
                                Text('اضبط القفاز قبل البدء بالترجمة',
                                    style: TextStyle(color: AppColors.text)),
                              ],
                            ),
                          ),
                        ] else ...[
                          const Text('الأجهزة القريبة',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 10),
                          if (_stage == _GloveStage.found ||
                              _stage == _GloveStage.connecting)
                            _devicePanel()
                          else
                            _panel(
                              Text(
                                _stage == _GloveStage.searching
                                    ? 'جاري البحث عن قفاز بَوْح...'
                                    : 'اضغط بحث للعثور على القفاز',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: AppColors.text),
                              ),
                            ),
                          const SizedBox(height: 18),
                          const Text('تأكد من تشغيل البلوتوث',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: AppColors.text, fontSize: 13)),
                        ],
                        const SizedBox(height: 20),
                        const Text(
                          'وضع المحاكاة • لا يتم الاتصال بجهاز فعلي',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.text, fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: _connected
                      ? _primaryButton(
                          'ابدأ الضبط',
                          () => _go(AppRoutes.calibration),
                        )
                      : _primaryButton(
                          _stage == _GloveStage.searching
                              ? 'جاري البحث...'
                              : _stage == _GloveStage.found
                                  ? 'إعادة البحث'
                                  : _stage == _GloveStage.connecting
                                      ? 'جاري الربط...'
                                      : 'بحث',
                          _busy ? null : _search,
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

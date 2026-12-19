import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../routes.dart';
import 'confirm_command_screen.dart';
import 'home_control_screen.dart';

enum _CommandStatus { sent, confirmed, failed }

class CommandStatusScreen extends StatefulWidget {
  const CommandStatusScreen({super.key});

  @override
  State<CommandStatusScreen> createState() => _CommandStatusScreenState();
}

class _CommandStatusScreenState extends State<CommandStatusScreen> {
  // Semantic status colors are local until shared tokens are agreed upon.
  static const _successBackground = Color(0xFFE7F1D9);
  static const _successText = Color(0xFF365D29);
  static const _sentBackground = Color(0xFFFFE8C5);
  static const _sentText = Color(0xFF805514);
  static const _failureBackground = Color(0xFFFFDAD6);
  static const _failureText = Color(0xFF912018);

  HomeControlCommand? _command;
  _CommandStatus? _status;
  Timer? _timer;
  bool _initialized = false;
  bool _returning = false;

  bool get _isSending => _status == _CommandStatus.sent;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    // A plain HomeControlCommand or a direct visit cannot send anything.
    final arguments = ModalRoute.of(context)?.settings.arguments;
    if (arguments is! ConfirmedHomeCommand) return;
    final command = arguments.takeForSimulation();
    if (command == null) return;

    _command = command;
    _status = _CommandStatus.sent;

    // Simulated response only. No Bluetooth, Wi-Fi or IoT request is made.
    // Four seconds allow the Sent state to be observed during testing.
    _timer = Timer(const Duration(seconds: 4), () {
      if (!mounted || _status != _CommandStatus.sent) return;
      setState(() {
        if (command.simulateFailure) {
          _status = _CommandStatus.failed;
        } else {
          // Update the same HomeDevice from MockData, only on success.
          command.device.isOn = command.turnOn;
          _status = _CommandStatus.confirmed;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _returnHome() {
    if (_isSending || _returning) return;
    _returning = true;
    if (_command != null && Navigator.canPop(context)) {
      // Confirm Command awaits this pop, then pops itself. Home Control
      // refreshes its device list when the original confirmation route ends.
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.homeControl);
    }
  }

  void _back() {
    if (_isSending || _returning) return;
    if (_command != null || !Navigator.canPop(context)) {
      _returnHome();
    } else {
      _returning = true;
      Navigator.pop(context);
    }
  }

  void _navigate(String route) {
    if (_returning) return;
    // SOS navigation remains available even while a mock response is pending.
    if (route == AppRoutes.sos) {
      Navigator.pushNamed(context, route);
      return;
    }
    if (_isSending) return;
    if (route == AppRoutes.homeControl) {
      _returnHome();
    } else {
      // Preserve the confirmation flow underneath this result screen.
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSending,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 12),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: _command == null
                                ? _buildMissingCommand()
                                : _buildResult(_command!),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: JoodHomeNavigation(onNavigate: _navigate),
      ),
    );
  }

  Widget _buildHeader() => Row(
    children: [
      Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: IconButton(
          tooltip: 'رجوع',
          onPressed: _isSending ? null : _back,
          icon: const Icon(
            Icons.arrow_forward_rounded,
            textDirection: TextDirection.ltr,
            color: Colors.white,
          ),
        ),
      ),
      const SizedBox(width: 8),
      const Expanded(
        child: Text('حالة الأمر', style: TextStyle(
          fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white,
        )),
      ),
      if (_command != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: _successBackground,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 9, color: _successText),
              SizedBox(width: 5),
              Text('القفاز متصل', style: TextStyle(
                color: _successText, fontSize: 11, fontWeight: FontWeight.w600,
              )),
            ],
          ),
        ),
    ],
  );

  Widget _buildResult(HomeControlCommand command) {
    final status = _status!;
    final Color background;
    final Color foreground;
    final IconData icon;
    final String label;
    final String title;
    final String description;

    switch (status) {
      case _CommandStatus.sent:
        background = _sentBackground;
        foreground = _sentText;
        icon = Icons.chevron_left_rounded;
        label = 'أُرسل (Sent)';
        title = command.title;
        description = 'تم إرسال الأمر بالمحاكاة، وبانتظار النتيجة.';
      case _CommandStatus.confirmed:
        background = _successBackground;
        foreground = _successText;
        icon = Icons.check_rounded;
        label = 'مؤكد (Confirmed)';
        title = 'تم ${command.turnOn ? 'تشغيل' : 'إيقاف'} ${command.deviceName}';
        description = 'نجح تنفيذ الأمر التجريبي وتحدّثت حالة الجهاز.';
      case _CommandStatus.failed:
        background = _failureBackground;
        foreground = _failureText;
        icon = Icons.close_rounded;
        label = 'فشل (Failed)';
        title = 'تعذّر ${command.title}';
        description = 'فشل الأمر التجريبي. لم تتغير حالة الجهاز.';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 205),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, textAlign: TextAlign.center, style: TextStyle(
                  color: foreground, fontSize: 14, fontWeight: FontWeight.w600,
                )),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(icon, color: foreground, size: 52),
                    const SizedBox(width: 10),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: TextStyle(color: foreground,
                          fontSize: 21, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 7),
                        Text('الجهاز: ${command.deviceName}', style: TextStyle(
                          color: foreground, fontSize: 14)),
                        const SizedBox(height: 5),
                        Text(description, style: TextStyle(
                          color: foreground, fontSize: 14)),
                      ],
                    )),
                  ],
                ),
                if (_isSending) ...[
                  const SizedBox(height: 18),
                  LinearProgressIndicator(
                    color: foreground,
                    backgroundColor: foreground.withAlpha(35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('محاكاة فقط • لا يتم الاتصال بأجهزة فعلية',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.text, fontSize: 12)),
        if (!_isSending) ...[
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _returnHome,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('العودة إلى التحكم بالمنزل'),
          ),
          if (status == _CommandStatus.failed) ...[
            const SizedBox(height: 8),
            // Retry deliberately returns to the device list. A fresh command
            // and explicit confirmation are required; never reuse a token.
            OutlinedButton(
              onPressed: _returnHome,
              child: const Text('إعادة المحاولة'),
            ),
            const SizedBox(height: 6),
            const Text('اختاري الأمر مرة أخرى وأكّدي إرساله من جديد.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.text, fontSize: 12)),
          ],
        ],
      ],
    );
  }

  Widget _buildMissingCommand() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(Icons.info_outline, color: AppColors.primary, size: 42),
      const SizedBox(height: 12),
      const Text('لا يوجد أمر مؤكد', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('اختاري أمرًا من التحكم بالمنزل وأكّديه أولًا. لم يُرسل أي أمر.',
        textAlign: TextAlign.center, style: TextStyle(color: AppColors.text)),
      const SizedBox(height: 20),
      FilledButton(onPressed: _returnHome, child: const Text('التحكم بالمنزل')),
    ],
  );
}

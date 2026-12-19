import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../routes.dart';
import 'home_control_screen.dart';

// Only this library can create a confirmed command. Opening Command Status
// directly from the test menu cannot authorize a home-control operation.
class ConfirmedHomeCommand {
  ConfirmedHomeCommand._(this.command);

  final HomeControlCommand command;
  bool _consumed = false;

  // Command Status must claim this token once before simulating a send.
  HomeControlCommand? takeForSimulation() {
    if (_consumed) return null;
    _consumed = true;
    return command;
  }
}

class ConfirmCommandScreen extends StatefulWidget {
  const ConfirmCommandScreen({super.key});

  @override
  State<ConfirmCommandScreen> createState() => _ConfirmCommandScreenState();
}

class _ConfirmCommandScreenState extends State<ConfirmCommandScreen> {
  static const _duration = Duration(seconds: 5);
  final Stopwatch _clock = Stopwatch();
  Timer? _timer;
  HomeControlCommand? _command;
  int _remaining = 5;
  double _progress = 1;
  bool _initialized = false;
  bool _finished = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final arguments = ModalRoute.of(context)?.settings.arguments;
    if (arguments is! HomeControlCommand) return;
    _command = arguments;
    _clock.start();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _finished) return;
      final route = ModalRoute.of(context);
      if (route?.isCurrent != true) {
        _stopTimer();
        setState(() => _finished = true);
        return;
      }
      final left = _duration.inMilliseconds - _clock.elapsedMilliseconds;
      if (left <= 0) {
        _cancel(timedOut: true);
        return;
      }
      setState(() {
        _remaining = (left / 1000).ceil();
        _progress = left / _duration.inMilliseconds;
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _clock.stop();
  }

  void _cancel({bool timedOut = false}) {
    if (_finished) return;
    _stopTimer();
    setState(() => _finished = true);
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (timedOut) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أُلغي الأمر تلقائيًا لانتهاء مهلة التأكيد.')),
      );
    }
    Navigator.pop(context);
  }

  Future<void> _confirm() async {
    final command = _command;
    if (_finished || command == null ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    // Check the actual elapsed time as well as the displayed countdown.
    if (_clock.elapsed >= _duration) {
      _cancel(timedOut: true);
      return;
    }
    _stopTimer();
    setState(() => _finished = true);
    final authorization = ConfirmedHomeCommand._(command);

    // No device state is changed here. Only Command Status can consume the
    // authorization and apply a successful simulated outcome.
    await Navigator.pushNamed<void>(
      context,
      AppRoutes.commandStatus,
      arguments: authorization,
    );
    // Keep the original Home Control route underneath until Status returns,
    // so it refreshes the shared device state only after the flow completes.
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final command = _command;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(command != null),
                    const SizedBox(height: 24),
                    if (command == null)
                      _buildMissingCommand()
                    else
                      _buildConfirmation(command),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool hasCommand) => Row(
    children: [
      Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: IconButton(
          tooltip: 'رجوع',
          onPressed: _finished ? null : () => _cancel(),
          icon: const Icon(Icons.arrow_forward_rounded,
            textDirection: TextDirection.ltr, color: Colors.white),
        ),
      ),
      const SizedBox(width: 8),
      const Expanded(
        child: Text('التحكم بالمنزل', maxLines: 2,
          style: TextStyle(color: Colors.white, fontSize: 22,
            fontWeight: FontWeight.bold)),
      ),
      if (hasCommand) ...[
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFE7F1D9),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 9, color: Color(0xFF365D29)),
              SizedBox(width: 5),
              Text('القفاز متصل', style: TextStyle(color: Color(0xFF365D29),
                fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _buildMissingCommand() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: AppColors.card,
      borderRadius: BorderRadius.circular(24)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.info_outline, color: AppColors.primary, size: 38),
        const SizedBox(height: 12),
        const Text('لم يتم اختيار أمر', textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('اختاري إشارة تجريبية من شاشة التحكم بالمنزل أولًا.',
          textAlign: TextAlign.center, style: TextStyle(color: AppColors.text)),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.homeControl),
          child: const Text('التحكم بالمنزل'),
        ),
      ],
    ),
  );

  Widget _buildConfirmation(HomeControlCommand command) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: AppColors.card,
      borderRadius: BorderRadius.circular(24)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('تم التعرف على الإشارة',
          style: TextStyle(color: AppColors.text, fontSize: 14)),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(color: AppColors.background,
                borderRadius: BorderRadius.circular(16)),
              child: Icon(command.device.type == 'light'
                ? Icons.lightbulb_outline_rounded : Icons.ac_unit_rounded,
                color: Colors.white, size: 42),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(command.title, style: const TextStyle(color: Colors.white,
                    fontSize: 23, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text('الجهاز: ${command.deviceName}',
                    style: const TextStyle(color: AppColors.text, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Semantics(
          label: 'الوقت المتبقي للتأكيد',
          value: '$_remaining ثوانٍ',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 12,
              backgroundColor: AppColors.background,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text('يُلغى الأمر تلقائيًا بعد $_remaining ثوانٍ إذا لم تؤكده',
          style: const TextStyle(color: AppColors.text, fontSize: 13)),
        const SizedBox(height: 8),
        const Text('محاكاة فقط • لا يتم إرسال أمر فعلي',
          style: TextStyle(color: AppColors.text, fontSize: 11)),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _finished ? null : _confirm,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.background,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          child: const Text('تأكيد وإرسال', style: TextStyle(fontSize: 18,
            fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: _finished ? null : () => _cancel(),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: AppColors.secondary),
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          child: const Text('إلغاء', style: TextStyle(fontSize: 17,
            fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
}

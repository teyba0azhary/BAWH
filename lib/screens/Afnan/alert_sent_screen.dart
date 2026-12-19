import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../routes.dart';
import 'caregiver_ui.dart';
import 'sos_screen.dart';

enum _Delivery { sending, sent, failed }

class AlertSentScreen extends StatefulWidget {
  const AlertSentScreen({super.key, this.request});
  final AlertRequest? request;

  @override
  State<AlertSentScreen> createState() => _AlertSentScreenState();
}

class _AlertSentScreenState extends State<AlertSentScreen> {
  final _states = <String, _Delivery>{};
  Timer? _timer;
  AlertRequest? _request;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    _request = widget.request ?? (args is AlertRequest ? args : null);
    final contacts = _request?.recipients;
    if (contacts != null && contacts.isNotEmpty) {
      _simulate(contacts.map((c) => c.id).toList(), retry: false);
    }
  }

  // Only simulate the selected recipients. A retry models restored service.
  void _simulate(List<String> ids, {required bool retry}) {
    final request = _request!;
    for (final id in ids) {
      _states[id] = _Delivery.sending;
    }
    _timer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        for (final id in ids) {
          final fails =
              !retry &&
              (switch (request.mode) {
                DeliveryDemo.success => false,
                DeliveryDemo.partial => id == request.recipients.last.id,
                DeliveryDemo.failed => true,
              });
          _states[id] = fails ? _Delivery.failed : _Delivery.sent;
        }
      });
    });
  }

  void _retry() {
    if (_timer?.isActive == true) return;
    final failed = _states.keys
        .where((id) => _states[id] == _Delivery.failed)
        .toList();
    if (failed.isEmpty) return;
    setState(() => _simulate(failed, retry: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _home() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = _request;
    if (request == null || request.recipients.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Panel(
                children: [
                  const Text('لا يوجد تنبيه نشط', style: heading),
                  const Text(
                    'ابدأ من زر الطوارئ واضغط لمدة ٣ ثوانٍ.',
                    style: hint,
                  ),
                  gap,
                  ActionButton(
                    'فتح الطوارئ',
                    () =>
                        Navigator.pushReplacementNamed(context, AppRoutes.sos),
                  ),
                  TextButton(
                    onPressed: _home,
                    child: const Text('العودة للرئيسية'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final sending = _states.containsValue(_Delivery.sending);
    final failed = _states.containsValue(_Delivery.failed);
    final partial = failed && _states.containsValue(_Delivery.sent);
    final title = sending
        ? 'جاري إرسال التنبيه...'
        : !failed
        ? 'تم إرسال التنبيه'
        : partial
        ? 'تم الإرسال لبعض المرافقين'
        : 'تعذّر إرسال التنبيه';
    final color = sending || failed ? AppColors.sos : const Color(0xff2d7c51);
    return EmergencyPage(
      center: (_) => SignalCircle(
        color: color,
        child: Icon(
          sending
              ? Icons.send_outlined
              : failed
              ? Icons.priority_high_rounded
              : Icons.check_rounded,
          size: 80,
          color: Colors.white,
        ),
      ),
      title: title,
      subtitle: 'محاكاة فقط، لم تُرسل رسائل SMS حقيقية.',
      extra: sending
          ? const Padding(
              padding: EdgeInsets.only(top: 14),
              child: SizedBox(
                width: 68,
                child: LinearProgressIndicator(color: AppColors.sos),
              ),
            )
          : null,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Panel(
            children: [
              const Text('حالة الإرسال للمرافقين', style: heading),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    request.locationAvailable
                        ? Icons.location_on_outlined
                        : Icons.location_off_outlined,
                    color: AppColors.text,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      request.locationAvailable
                          ? 'الموقع التجريبي مرفق'
                          : 'الموقع غير متاح، الإرسال بدون موقع',
                      style: hint,
                    ),
                  ),
                ],
              ),
              for (final contact in request.recipients) ...[
                const Divider(color: AppColors.secondary, height: 22),
                _RecipientRow(name: contact.name, state: _states[contact.id]!),
              ],
            ],
          ),
          if (!sending) ...[
            gap,
            if (failed) ...[
              ActionButton(
                'إعادة محاولة الإرسال الفاشل',
                _retry,
                icon: Icons.refresh,
              ),
              TextButton(
                onPressed: _home,
                child: const Text('العودة للرئيسية'),
              ),
            ] else
              ActionButton('تم', _home),
          ],
        ],
      ),
    );
  }
}

class _RecipientRow extends StatelessWidget {
  const _RecipientRow({required this.name, required this.state});
  final String name;
  final _Delivery state;

  @override
  Widget build(BuildContext context) {
    final (text, icon, color) = switch (state) {
      _Delivery.sending => ('جارٍ الإرسال', Icons.schedule, AppColors.text),
      _Delivery.sent => (
        'تم الإرسال',
        Icons.check_circle,
        const Color(0xffb7e8c6),
      ),
      _Delivery.failed => (
        'فشل الإرسال',
        Icons.error_outline,
        const Color(0xffffa299),
      ),
    };
    return Row(
      children: [
        Expanded(child: Text(name, style: heading)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            textAlign: TextAlign.end,
            style: TextStyle(color: color),
          ),
        ),
        const SizedBox(width: 6),
        Icon(icon, color: color, size: 22),
      ],
    );
  }
}

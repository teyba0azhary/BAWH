import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_theme.dart';
import '../../data/mock_data.dart';
import '../../models/caregiver.dart';
import '../../routes.dart';
import 'caregiver_ui.dart';

enum DeliveryDemo { success, partial, failed }

// Take one immutable snapshot when the hold completes. No device APIs are used.
class AlertRequest {
  AlertRequest(Iterable<Caregiver> contacts, this.mode, this.locationAvailable)
    : recipients = List<Caregiver>.unmodifiable(contacts);
  final List<Caregiver> recipients;
  final DeliveryDemo mode;
  final bool locationAvailable;
}

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _duration = Duration(seconds: 3);
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: _duration,
  );
  Timer? _deadline;
  int? _pointer;
  bool _busy = false;
  bool _location = true;
  DeliveryDemo _mode = DeliveryDemo.success;
  int _seconds = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _progress.addListener(() {
      final next = (3 - _progress.value * 3).ceil().clamp(1, 3);
      if (_pointer != null && next != _seconds) {
        HapticFeedback.selectionClick();
        setState(() => _seconds = next);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _cancel();
  }

  void _start(PointerDownEvent event) {
    if (_busy || _pointer != null || event.buttons != 1) return;
    setState(() {
      _pointer = event.pointer;
      _seconds = 3;
    });
    HapticFeedback.selectionClick();
    _progress.forward(from: 0);
    _deadline = Timer(_duration, _confirm);
  }

  void _cancel([PointerEvent? event]) {
    if (_pointer == null || event != null && event.pointer != _pointer) return;
    _deadline?.cancel();
    setState(() => _pointer = null);
    _progress.reset();
  }

  Future<void> _confirm() async {
    if (_pointer == null || _busy) return;
    _cancel();
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _busy = true;
    if (MockData.caregivers.isEmpty) {
      final add = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('ما عندك مرافق للطوارئ'),
          content: const Text('أضف مرافقًا أولًا، ثم اضغط مطوّلًا من جديد.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('إضافة مرافق'),
            ),
          ],
        ),
      );
      if (mounted && add == true) {
        await Navigator.pushNamed(context, AppRoutes.savedCaregivers);
      }
      if (mounted) setState(() => _busy = false);
      return;
    }
    final request = AlertRequest(MockData.caregivers, _mode, _location);
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.alertSent,
      arguments: request,
    );
  }

  Future<void> _options() async {
    if (_pointer != null || _busy) return;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) => StatefulBuilder(
        builder: (c, refresh) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          children: [
            const Text('إعدادات المحاكاة', style: heading),
            const Text(
              'هذه تجربة فقط، لا يُطلب موقعك ولا تُرسل رسائل.',
              style: hint,
            ),
            SwitchListTile(
              title: const Text('الموقع التجريبي متاح'),
              value: _location,
              onChanged: (v) => refresh(() => _location = v),
            ),
            for (final item in const {
              DeliveryDemo.success: 'نجاح الإرسال للجميع',
              DeliveryDemo.partial: 'فشل آخر مستلم فقط',
              DeliveryDemo.failed: 'فشل الإرسال للجميع',
            }.entries)
              ListTile(
                trailing: Icon(
                  _mode == item.key
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                selected: _mode == item.key,
                title: Text(item.value),
                onTap: () => refresh(() => _mode = item.key),
              ),
            ActionButton('تم', () => Navigator.pop(sheet)),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _deadline?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final holding = _pointer != null;
    return EmergencyPage(
      action: IconButton(
        tooltip: 'إعدادات المحاكاة',
        onPressed: holding ? null : _options,
        icon: const Icon(Icons.tune_rounded, color: AppColors.text),
      ),
      center: (size) => Semantics(
        label: 'اضغط مطوّلًا ٣ ثوانٍ لتجربة تنبيه الطوارئ',
        button: true,
        child: ClipOval(
          child: Listener(
            key: const ValueKey('sos-hold'),
            behavior: HitTestBehavior.opaque,
            onPointerDown: _start,
            onPointerUp: _cancel,
            onPointerCancel: _cancel,
            onPointerMove: (e) {
              if ((e.localPosition - Offset(size / 2, size / 2)).distance >
                  size / 2) {
                _cancel(e);
              }
            },
            child: SignalCircle(
              color: AppColors.sos,
              progress: holding ? _progress : null,
              child: holding
                  ? FittedBox(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '٠١٢٣'[_seconds],
                            style: heading.copyWith(fontSize: 62, height: 1.2),
                          ),
                          const Text('ثوانٍ متبقية', style: heading),
                        ],
                      ),
                    )
                  : Text(
                      'SOS',
                      style: heading.copyWith(fontSize: 54, letterSpacing: 1),
                    ),
            ),
          ),
        ),
      ),
      title: holding ? 'استمر بالضغط...' : 'اضغط مطوّلًا ٣ ثوانٍ',
      subtitle: holding ? 'ارفع إصبعك للإلغاء' : 'لإرسال تنبيه طوارئ للمرافق',
      extra: const Chip(
        avatar: Icon(Icons.vibration, size: 17),
        label: Text('اهتزاز مع كل ثانية'),
        backgroundColor: AppColors.card,
        side: BorderSide.none,
      ),
      bottom: Panel(
        children: [
          const Text('يوصل للمرافق في المحاكاة', style: heading),
          for (final row in [
            (
              Icons.location_on_outlined,
              _location ? 'موقعك التجريبي' : 'الموقع غير متاح، نتابع بدونه',
            ),
            (Icons.person_outline, 'اسمك ورقم جوالك'),
            (Icons.sms_outlined, 'رسالة SMS تجريبية فقط'),
          ])
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: AppColors.sos.withValues(alpha: 0.12),
                    child: Icon(
                      row.$1,
                      color: const Color(0xffff665b),
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(row.$2, style: hint)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class EmergencyPage extends StatelessWidget {
  const EmergencyPage({
    super.key,
    required this.center,
    required this.title,
    required this.subtitle,
    required this.bottom,
    this.extra,
    this.action,
  });
  final Widget Function(double) center;
  final String title, subtitle;
  final Widget bottom;
  final Widget? extra, action;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: LayoutBuilder(
            builder: (context, bounds) {
              final size = math.min(
                284.0,
                math.min(
                  bounds.maxWidth - 52,
                  math.max(172.0, bounds.maxHeight * .34),
                ),
              );
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [
                          ScreenHeader('الطوارئ', action: action),
                          const SizedBox(height: 28),
                          SizedBox.square(dimension: size, child: center(size)),
                          const SizedBox(height: 24),
                          Text(
                            title,
                            style: heading.copyWith(fontSize: 23),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: hint,
                            textAlign: TextAlign.center,
                          ),
                          ?extra,
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: bottom,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class SignalCircle extends StatelessWidget {
  const SignalCircle({
    super.key,
    required this.color,
    required this.child,
    this.progress,
  });
  final Color color;
  final Widget child;
  final Animation<double>? progress;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color.withValues(alpha: 0.12),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: const EdgeInsets.all(11),
          child: AnimatedBuilder(
            animation: progress ?? const AlwaysStoppedAnimation(1.0),
            builder: (_, _) => CircularProgressIndicator(
              strokeWidth: 12,
              color: color,
              backgroundColor: color.withValues(alpha: 0.25),
              value: progress?.value ?? 1,
              strokeCap: StrokeCap.round,
            ),
          ),
        ),
        FractionallySizedBox(
          widthFactor: .7,
          heightFactor: .7,
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Center(child: FittedBox(child: child)),
            ),
          ),
        ),
      ],
    ),
  );
}

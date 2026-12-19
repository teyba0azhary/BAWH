import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../data/mock_data.dart';
import '../../models/gesture.dart';
import '../../models/home_device.dart';
import '../../routes.dart';

// Route arguments for the confirmation screen. Creating an argument does not
// send a command or change the device. A later screen must confirm it first.
class HomeControlCommand {
  const HomeControlCommand({
    required this.device,
    required this.gesture,
    required this.turnOn,
    this.simulateFailure = false,
  });

  final HomeDevice device;
  final Gesture gesture;
  final bool turnOn;
  final bool simulateFailure;

  String get title => gesture.arabicText;
  String get deviceName => device.type == 'light' ? 'إضاءة الصالة' : device.name;
}

class HomeControlScreen extends StatefulWidget {
  const HomeControlScreen({super.key, this.gloveReady = true});

  // Standalone prototype default. The team can pass the shared glove/session
  // state after integration; this is not a real Bluetooth connection.
  final bool gloveReady;

  @override
  State<HomeControlScreen> createState() => _HomeControlScreenState();
}

class _HomeControlScreenState extends State<HomeControlScreen> {
  static const _gestures = <Gesture>[
    Gesture(id: 'hc-light-on', label: 'Turn Light On', arabicText: 'تشغيل الإضاءة', category: GestureCategory.homeControl),
    Gesture(id: 'hc-light-off', label: 'Turn Light Off', arabicText: 'إيقاف الإضاءة', category: GestureCategory.homeControl),
    Gesture(id: 'hc-ac-on', label: 'Turn AC On', arabicText: 'تشغيل المكيف', category: GestureCategory.homeControl),
    Gesture(id: 'hc-ac-off', label: 'Turn AC Off', arabicText: 'إيقاف المكيف', category: GestureCategory.homeControl),
  ];

  bool _openingCommand = false;

  List<HomeDevice> get _devices => MockData.homeDevices
      .where((device) => device.type == 'light' || device.type == 'ac')
      .toList();

  List<HomeControlCommand> _commands({bool simulateFailure = false}) {
    final result = <HomeControlCommand>[];
    for (final device in _devices) {
      final index = device.type == 'light' ? 0 : 2;
      for (final turnOn in [true, false]) {
        result.add(HomeControlCommand(
          device: device,
          gesture: _gestures[index + (turnOn ? 0 : 1)],
          turnOn: turnOn,
          simulateFailure: simulateFailure,
        ));
      }
    }
    return result;
  }

  HomeControlCommand? get _suggestedCommand {
    final devices = _devices;
    if (devices.isEmpty) return null;
    final device = devices.firstWhere(
      (item) => item.type == 'light',
      orElse: () => devices.first,
    );
    return _commands().firstWhere(
      (command) => identical(command.device, device) && command.turnOn != device.isOn,
    );
  }

  Future<void> _requestConfirmation(HomeControlCommand command) async {
    if (_openingCommand || !widget.gloveReady) return;
    setState(() => _openingCommand = true);
    try {
      // No changes to device.isOn are made in this screen.
      await Navigator.pushNamed(context, AppRoutes.confirmCommand, arguments: command);
    } finally {
      // The shared HomeDevice objects can be refreshed after the route returns.
      if (mounted) setState(() => _openingCommand = false);
    }
  }

  Future<void> _chooseCommand() async {
    if (_openingCommand || !widget.gloveReady) return;
    var simulateFailure = false;
    final command = await showModalBottomSheet<HomeControlCommand>(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .72),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                const Text('اختيار إشارة تجريبية', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('اختاري الأمر ونتيجة المحاكاة للاختبار. لن يُرسل أي أمر قبل التأكيد.', style: TextStyle(color: AppColors.text)),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('محاكاة فشل الأمر'),
                  subtitle: const Text('عند إيقاف الخيار، تكون النتيجة نجاحًا تجريبيًا.'),
                  value: simulateFailure,
                  onChanged: (value) => setSheetState(() => simulateFailure = value),
                ),
                const Divider(color: AppColors.secondary),
                for (final command in _commands(simulateFailure: simulateFailure))
                  ListTile(
                    leading: Icon(_deviceIcon(command.device), color: AppColors.primary),
                    title: Text(command.title),
                    subtitle: Text(command.deviceName),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Navigator.pop(sheetContext, command),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || command == null) return;
    await _requestConfirmation(command);
  }

  void _navigate(String route) {
    if (_openingCommand || route == AppRoutes.homeControl) return;
    if (route == AppRoutes.sos) {
      Navigator.pushNamed(context, route);
    } else {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  IconData _deviceIcon(HomeDevice device) =>
      device.type == 'light' ? Icons.lightbulb_outline_rounded : Icons.ac_unit_rounded;

  void _showStatuses() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              Text('الحالات الممكنة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              _StatusInfo(icon: Icons.chevron_left_rounded, color: Color(0xFFF2CC87), title: 'أُرسل (Sent)', description: 'تم إرسال الأمر بالمحاكاة، وبانتظار النتيجة.'),
              SizedBox(height: 12),
              _StatusInfo(icon: Icons.check_rounded, color: Color(0xFFB5D99C), title: 'مؤكد (Confirmed)', description: 'نجح الأمر التجريبي وتحدثت حالة الجهاز.'),
              SizedBox(height: 12),
              _StatusInfo(icon: Icons.close_rounded, color: Color(0xFFFFA59E), title: 'فشل (Failed)', description: 'فشل الأمر التجريبي ولم تتغير حالة الجهاز.'),
              SizedBox(height: 12),
              Text('هذه الحالات تجريبية ولا تتصل بأجهزة منزلية حقيقية.', style: TextStyle(color: AppColors.text)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suggested = _suggestedCommand;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          children: [
            Row(
              children: [
                Material(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  child: IconButton(
                    tooltip: 'رجوع',
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacementNamed(context, AppRoutes.home);
                      }
                    },
                    icon: const Icon(Icons.arrow_forward_rounded, textDirection: TextDirection.ltr, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(child: Text('التحكم بالمنزل', maxLines: 2, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white))),
                const SizedBox(width: 6),
                _DeviceBadge(active: widget.gloveReady, label: widget.gloveReady ? 'القفاز متصل' : 'القفاز غير متصل'),
              ],
            ),
            const SizedBox(height: 6),
            const Align(alignment: AlignmentDirectional.centerEnd, child: Text('حالة القفاز تجريبية', style: TextStyle(fontSize: 10, color: AppColors.text))),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(24)),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: Colors.white.withAlpha(90), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.touch_app_outlined, color: AppColors.background, size: 28),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.gloveReady ? 'نفّذ إشارة الأمر' : 'وصّل القفاز أولًا', style: const TextStyle(color: AppColors.background, fontSize: 19, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(widget.gloveReady ? 'يتعرّف التطبيق على الإشارة بالمحاكاة ويطلب تأكيد الأمر.' : 'يجب تجهيز القفاز قبل محاكاة الأوامر.', style: const TextStyle(color: AppColors.background, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('الأجهزة', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            for (final device in _devices) ...[
              _DeviceCard(device: device, icon: _deviceIcon(device)),
              const SizedBox(height: 18),
            ],
            if (_devices.isEmpty) const Text('لا توجد أجهزة مدعومة', style: TextStyle(color: AppColors.text)),
            Center(child: TextButton(onPressed: _showStatuses, child: const Text('ما المقصود بالحالات؟', style: TextStyle(color: Colors.white, decoration: TextDecoration.underline)))),
            const SizedBox(height: 4),
            if (!widget.gloveReady)
              FilledButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.connectGlove), child: const Text('توصيل القفاز'))
            else if (suggested != null) ...[
              FilledButton(
                onPressed: _openingCommand ? null : () => _requestConfirmation(suggested),
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.background, minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
                child: Text('جرّب أمر: ${suggested.title}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              TextButton(onPressed: _openingCommand ? null : _chooseCommand, child: const Text('اختيار أمر تجريبي آخر')),
            ],
            const SizedBox(height: 8),
            const Text('محاكاة فقط • لا يتم التحكم بأجهزة فعلية', textAlign: TextAlign.center, style: TextStyle(color: AppColors.text, fontSize: 12)),
          ],
        ),
      ),
      bottomNavigationBar: JoodHomeNavigation(onNavigate: _navigate),
    );
  }
}

// Semantic status colors are local until the team agrees on shared tokens.
class _DeviceBadge extends StatelessWidget {
  const _DeviceBadge({required this.active, required this.label});
  final bool active;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFF365D29) : AppColors.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(color: active ? const Color(0xFFE7F1D9) : AppColors.background, borderRadius: BorderRadius.circular(30)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 9, color: color),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device, required this.icon});
  final HomeDevice device;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(21)),
    child: Row(
      children: [
        Container(
          width: 51,
          height: 51,
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: Colors.white, size: 35),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(device.type == 'light' ? 'إضاءة الصالة' : device.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600))),
        const SizedBox(width: 6),
        _DeviceBadge(active: device.isOn, label: device.isOn ? 'قيد التشغيل' : 'متوقف'),
      ],
    ),
  );
}

class _StatusInfo extends StatelessWidget {
  const _StatusInfo({required this.icon, required this.color, required this.title, required this.description});
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 28)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(description, style: const TextStyle(color: AppColors.text))])),
    ],
  );
}

// Temporary navigation for Jood's home-control screens only. The bounded row
// prevents the SOS button from consuming the full screen height.
class JoodHomeNavigation extends StatelessWidget {
  const JoodHomeNavigation({super.key, required this.onNavigate});
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.secondary.withAlpha(100))),
        child: Row(
          children: [
            _tab('الرئيسية', Icons.grid_view_rounded, AppRoutes.home),
            _tab('الترجمة', Icons.back_hand_outlined, AppRoutes.translation),
            Expanded(
              child: Transform.translate(
                offset: const Offset(0, -10),
                child: Center(
                  heightFactor: 1,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Material(
                      color: AppColors.sos,
                      shape: const CircleBorder(),
                      elevation: 4,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => onNavigate(AppRoutes.sos),
                        child: const SizedBox.square(dimension: 54, child: Center(child: Text('SOS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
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

  Widget _tab(String label, IconData icon, String route) {
    final selected = route == AppRoutes.homeControl;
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
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, color: color, size: 21),
                  const SizedBox(height: 4),
                  Text(label, textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 11)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

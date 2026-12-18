import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../data/mock_data.dart';
import '../../routes.dart';
import 'connect_glove_screen.dart';

// Translation history for the current app session.
class BawhHistory {
  static final List<String> _words = <String>[];

  static List<String> get words => List<String>.unmodifiable(_words);

  static void add(String word) {
    final trimmed = word.trim();
    if (trimmed.isEmpty) return;
    _words.insert(0, trimmed);
    if (_words.length > 8) _words.removeLast();
  }

  static void clear() => _words.clear();
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _border = Color(0xFF2A3656);
  static const _tealShade = Color(0xFF1F3B4D);

  Future<void> _go(String route) async {
    await Navigator.pushNamed(context, route);
    if (mounted) setState(() {});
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

  Widget _circleIcon(IconData icon,
      {Color background = _tealShade,
      Color foreground = AppColors.primary,
      double size = 44}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, color: foreground, size: size * 0.53),
    );
  }

  Widget _header() {
    return Row(
      children: [
        _circleIcon(Icons.pan_tool_outlined),
        const SizedBox(width: 9),
        const Text(
          'بَوْح',
          style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.primary),
        ),
        const Spacer(),
        Material(
          color: AppColors.card,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'الإعدادات',
            onPressed: () => _go(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ),
      ],
    );
  }

  Widget _statusPill(bool connected) {
    final background =
        connected ? const Color(0xFFE8F2DC) : const Color(0xFF2A3656);
    final foreground =
        connected ? const Color(0xFF2F5A1A) : AppColors.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: background,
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
              color: connected ? const Color(0xFF3D8B2F) : AppColors.text,
            ),
          ),
          const SizedBox(width: 5),
          Text(connected ? 'القفاز متصل' : 'غير متصل',
              style: TextStyle(
                  color: foreground,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _statBox(String title, Widget content) {
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(color: AppColors.text, fontSize: 12)),
          const SizedBox(height: 5),
          Expanded(child: content),
        ],
      ),
    );
  }

  Widget _gloveCard() {
    final connected = GloveSession.connected;
    return _panel(
      Column(
        children: [
          InkWell(
            onTap: () => _go(AppRoutes.connectGlove),
            child: Row(
              children: [
                _circleIcon(
                  Icons.pan_tool_outlined,
                  background: connected ? AppColors.primary : _tealShade,
                  foreground: connected ? AppColors.background : AppColors.primary,
                  size: 47,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'قفاز بَوْح',
                        style: TextStyle(fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        connected ? 'متصل عبر البلوتوث' : 'اضغط لربط القفاز',
                        style: const TextStyle(
                            color: AppColors.text, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                _statusPill(connected),
              ],
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _statBox(
                  'البطارية',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        connected ? '${GloveSession.demoBattery}%' : '—',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: connected
                              ? GloveSession.demoBattery / 100
                              : 0,
                          minHeight: 6,
                          backgroundColor: _border,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _statBox(
                  'آخر ضبط',
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 16, color: AppColors.text),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          GloveSession.calibrated ? 'اليوم' : 'لم يُضبط',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required String title,
    required String description,
    required IconData icon,
    required String route,
    bool highlighted = false,
  }) {
    final foreground =
        highlighted ? AppColors.background : Colors.white;
    return Material(
      color: highlighted ? AppColors.primary : AppColors.card,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: highlighted ? AppColors.primary : _border),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _go(route),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _circleIcon(
                icon,
                size: 37,
                background: highlighted ? AppColors.background : _tealShade,
                foreground: highlighted ? Colors.white : AppColors.primary,
              ),
              const Spacer(),
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: foreground,
                      fontSize: 15)),
              const SizedBox(height: 3),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: highlighted ? AppColors.background : AppColors.text,
                    fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickAccess() {
    return GridView(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 117,
      ),
      children: [
        _tile(
          title: 'الترجمة',
          description: 'إشارات مختارة إلى نص وصوت',
          icon: Icons.pan_tool_outlined,
          route: AppRoutes.translation,
          highlighted: true,
        ),
        _tile(
          title: 'الاستماع',
          description: 'كلام الشخص السامع كنص',
          icon: Icons.hearing,
          route: AppRoutes.listening,
        ),
        _tile(
          title: 'التحكم بالمنزل',
          description: 'الإضاءة والمكيف',
          icon: Icons.home_outlined,
          route: AppRoutes.homeControl,
        ),
        _tile(
          title: 'ضبط القفاز',
          description: 'لدقة أعلى في التعرف',
          icon: Icons.tune,
          route: AppRoutes.calibration,
        ),
      ],
    );
  }

  Widget _recentWords() {
    final history = BawhHistory.words;
    final isExample = history.isEmpty;
    final words = isExample
        ? MockData.gestures.map((gesture) => gesture.arabicText).toList()
        : history.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              isExample ? 'أمثلة الكلمات' : 'آخر الكلمات',
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => _go(AppRoutes.translation),
              child: const Text('عرض الكل'),
            ),
          ],
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (int i = 0; i < words.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: i == 0 ? AppColors.primary : AppColors.card,
                  border: Border.all(color: _border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  words[i],
                  style: TextStyle(
                      color: i == 0 ? AppColors.background : Colors.white,
                      fontSize: 13),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _emergencyCard() {
    final ready = MockData.caregivers.isNotEmpty;
    return InkWell(
      onTap: () => _go(AppRoutes.savedCaregivers),
      borderRadius: BorderRadius.circular(18),
      child: _panel(
        Row(
          children: [
            _circleIcon(Icons.shield_outlined,
                background: const Color(0xFFFFE4E4),
                foreground: AppColors.sos,
                size: 43),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ready ? 'تنبيه الطوارئ جاهز' : 'أضف مساعدًا للطوارئ',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text(
                    'إدارة المساعدين المسجلين',
                    style: TextStyle(color: AppColors.text, fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(ready ? 'مفعّل ✓' : 'إضافة',
                style: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ],
        ),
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
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    children: [
                      _header(),
                      const SizedBox(height: 12),
                      const Text(
                        'أهلاً، كيف نقدر نساعدك اليوم؟',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 22),
                      ),
                      const SizedBox(height: 12),
                      _gloveCard(),
                      const SizedBox(height: 14),
                      const Text(
                        'وصول سريع',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 9),
                      _quickAccess(),
                      const SizedBox(height: 11),
                      _recentWords(),
                      const SizedBox(height: 12),
                      _emergencyCard(),
                      const SizedBox(height: 12),
                      const Text(
                        'نسخة المحاكاة',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: AppColors.text),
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

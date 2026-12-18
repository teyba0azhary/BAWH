enum GestureCategory { communication, homeControl }

class Gesture {
  final String id;
  final String label;
  final String arabicText;
  final GestureCategory category;
  const Gesture({
    required this.id,
    required this.label,
    required this.arabicText,
    required this.category,
  });
}

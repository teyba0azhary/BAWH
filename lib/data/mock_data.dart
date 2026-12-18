import '../models/gesture.dart';
import '../models/home_device.dart';
import '../models/caregiver.dart';

class MockData {
  static const List<Gesture> gestures = [
    Gesture(
      id: '1',
      label: 'Hello',
      arabicText: 'مرحباً',
      category: GestureCategory.communication,
    ),
    Gesture(
      id: '2',
      label: 'Need',
      arabicText: 'أحتاج',
      category: GestureCategory.communication,
    ),
    Gesture(
      id: '3',
      label: 'Water',
      arabicText: 'ماء',
      category: GestureCategory.communication,
    ),
    Gesture(
      id: '4',
      label: 'Thanks',
      arabicText: 'شكراً',
      category: GestureCategory.communication,
    ),
  ];

  static final List<HomeDevice> homeDevices = [
    HomeDevice(
      id: '1',
      name: 'الإضاءة',
      type: 'light',
    ),
    HomeDevice(
      id: '2',
      name: 'المكيف',
      type: 'ac',
    ),
  ];

  static final List<Caregiver> caregivers = [
    const Caregiver(
      id: '1',
      name: 'مساعد تجريبي',
      phone: '0500000000',
      relationship: 'الأم',
    ),
  ];
}
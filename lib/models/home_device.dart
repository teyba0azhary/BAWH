class HomeDevice {
  final String id;
  final String name;
  final String type;
  bool isOn;
  HomeDevice({
    required this.id,
    required this.name,
    required this.type,
    this.isOn = false,
  });
}

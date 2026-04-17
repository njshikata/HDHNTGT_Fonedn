// file: device_model.dart

/// Model đại diện cho một linh kiện cụ thể (PIR, GAS, Lửa, Nhiệt độ...)
class DeviceComponent {
  final String componentName;
  final String latestValue;
  final String lastUpdated;
  final bool isAlarm;

  DeviceComponent({
    required this.componentName,
    required this.latestValue,
    required this.lastUpdated,
    required this.isAlarm,
  });

  factory DeviceComponent.fromJson(Map<String, dynamic> json) {
    return DeviceComponent(
      componentName: json['componentName'] ?? '',
      latestValue: json['latestValue']?.toString() ?? '',
      lastUpdated: json['lastUpdated'] ?? '',
      isAlarm: json['isAlarm'] ?? false,
    );
  }
}

/// Model đại diện cho một thiết bị ESP32 tổng thể
class DeviceSnapshot {
  final String macAddress;
  final String deviceName;
  final bool isOnline;
  final String doorStatus;
  final String alarmStatus;
  final bool? buzzerEnabled; // Có thể null nếu DB chưa set
  final String lcdText;
  final String lastSync;
  final List<DeviceComponent> components;

  DeviceSnapshot({
    required this.macAddress,
    required this.deviceName,
    required this.isOnline,
    required this.doorStatus,
    required this.alarmStatus,
    this.buzzerEnabled,
    required this.lcdText,
    required this.lastSync,
    required this.components,
  });

  factory DeviceSnapshot.fromJson(Map<String, dynamic> json) {
    var list = json['components'] as List? ?? [];
    List<DeviceComponent> componentList =
    list.map((i) => DeviceComponent.fromJson(i)).toList();

    return DeviceSnapshot(
      macAddress: json['macAddress'] ?? '',
      deviceName: json['deviceName'] ?? '',
      isOnline: json['isOnline'] ?? false,
      doorStatus: json['doorStatus'] ?? 'CLOSED',
      alarmStatus: json['alarmStatus'] ?? 'OFF',
      buzzerEnabled: json['buzzerEnabled'],
      lcdText: json['lcdText'] ?? '',
      lastSync: json['lastSync'] ?? '',
      components: componentList,
    );
  }

  /// Hàm tiện ích: Trích xuất nhanh giá trị của một linh kiện bất kỳ theo tên
  /// Ví dụ: device.getComponentValue("NHIET_DO")
  String getComponentValue(String name, {String fallback = "N/A"}) {
    try {
      final comp = components.firstWhere((c) => c.componentName == name);
      return comp.latestValue;
    } catch (e) {
      return fallback;
    }
  }

  /// Kiểm tra xem một linh kiện cụ thể có đang ở trạng thái báo động không
  bool isComponentAlarm(String name) {
    try {
      final comp = components.firstWhere((c) => c.componentName == name);
      return comp.isAlarm;
    } catch (e) {
      return false;
    }
  }
}
class DeviceExtra {
  final String macAddress;
  final String alarmStatus;
  final String lcdLine1;
  final String lcdLine2;
  final bool buzzerEnabled; // 🔥 THÊM DÒNG NÀY

  DeviceExtra({
    required this.macAddress,
    required this.alarmStatus,
    required this.lcdLine1,
    required this.lcdLine2,
    required this.buzzerEnabled, // 🔥 THÊM DÒNG NÀY
  });

  factory DeviceExtra.fromJson(Map<String, dynamic> json) {
    return DeviceExtra(
      macAddress: json['macAddress'] ?? '',
      alarmStatus: json['alarmStatus'] ?? 'OFF',
      lcdLine1: json['lcdLine1'] ?? '',
      lcdLine2: json['lcdLine2'] ?? '',
      buzzerEnabled: json['buzzerEnabled'] ?? true, // 🔥 THÊM DÒNG NÀY
    );
  }
}
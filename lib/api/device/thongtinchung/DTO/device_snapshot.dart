import 'package:fonend_nhug/api/device/thongtinchung/DTO/device_log_response.dart';

class DeviceSnapshot {
  final String macAddress;
  final String deviceName;
  final bool isOnline;

  // 🟢 TRẠNG THÁI CHẤP HÀNH (ESP1 & ESP2 dùng chung bảng)
  final String doorStatus;  // "OPEN"/"CLOSED" (ESP2 dùng làm trạng thái Đèn Trắng)
  final String alarmStatus; // "ON"/"OFF"
  final String lcdText;     // Chữ hiện trên LCD/OLED

  final DateTime? lastSync;
  final List<DeviceLogResponse> components;

  // 🔔 CƠ CHẾ ĐIỀU KHIỂN HỆ THỐNG
  final bool buzzerEnabled;         // Quyền sử dụng còi (Master Switch)
  final bool isIntruderMailEnabled; // Cờ cấp phép gửi Mail khi có người (Xâm nhập)
  final bool isAssetMailEnabled;    // Cờ cấp phép gửi Mail khi mất đồ (Tài sản)

  DeviceSnapshot({
    required this.macAddress,
    required this.deviceName,
    required this.isOnline,
    required this.doorStatus,
    required this.alarmStatus,
    required this.lcdText,
    required this.buzzerEnabled,
    required this.isIntruderMailEnabled, // 🔥 Thêm mới
    required this.isAssetMailEnabled,    // 🔥 Thêm mới
    required this.lastSync,
    required this.components,
  });

  factory DeviceSnapshot.fromJson(Map<String, dynamic> json) {
    return DeviceSnapshot(
      macAddress: json['macAddress'] ?? '',
      deviceName: json['deviceName'] ?? '',
      isOnline: json['isOnline'] ?? false,

      // 🟢 MAPPING DỮ LIỆU TỪ JSON BACKEND
      doorStatus: json['doorStatus'] ?? 'CLOSED',
      alarmStatus: json['alarmStatus'] ?? 'OFF',
      lcdText: json['lcdText'] ?? '',

      // Khớp chính xác tên biến với Backend (isBuzzerEnabled, isIntruderMailEnabled...)
      buzzerEnabled: json['buzzerEnabled'] ?? json['isBuzzerEnabled'] ?? true,
      isIntruderMailEnabled: json['isIntruderMailEnabled'] ?? false,
      isAssetMailEnabled: json['isAssetMailEnabled'] ?? false,

      lastSync: json['lastSync'] != null
          ? DateTime.tryParse(json['lastSync'].toString())
          : null,

      // Map danh sách cảm biến (PIR, Lửa, Gas, Nhiệt độ...)
      components: json['components'] != null
          ? (json['components'] as List<dynamic>)
          .map((e) => DeviceLogResponse.fromJson(e as Map<String, dynamic>))
          .toList()
          : [],
    );
  }
}
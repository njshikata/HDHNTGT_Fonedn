// file: api_thietbi.dart
import 'dart:convert';
import 'package:fonend_nhug/api/chtabot/chatbot_model.dart';
import 'package:http/http.dart' as http;
import 'package:fonend_nhug/api/ApiConfig.dart';
import 'device_model.dart';

class API_ThietBI {
  static final String _baseUrl = ApiConfig.baseUrl;

  // ==============================================================
  // 1. LẤY DỮ LIỆU (GET)
  // ==============================================================

  /// Lấy toàn bộ thiết bị và trạng thái linh kiện
  static Future<List<DeviceSnapshot>> getAllDevices() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/devices/all'));
      if (response.statusCode == 200) {
        // utf8.decode để không bị lỗi font tiếng Việt khi Backend trả về
        final List<dynamic> jsonList = jsonDecode(utf8.decode(response.bodyBytes));
        return jsonList.map((json) => DeviceSnapshot.fromJson(json)).toList();
      }
      throw Exception('Lỗi Server: ${response.statusCode}');
    } catch (e) {
      throw Exception('Không thể kết nối đến Server: $e');
    }
  }

  /// Lấy snapshot của 1 thiết bị cụ thể qua MAC
  static Future<DeviceSnapshot> getDeviceSnapshot(String mac) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/devices/snapshot/$mac'));
      if (response.statusCode == 200) {
        return DeviceSnapshot.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      }
      throw Exception('Không tìm thấy thiết bị');
    } catch (e) {
      throw Exception('Lỗi: $e');
    }
  }

  // ==============================================================
  // 2. ĐIỀU KHIỂN & CÀI ĐẶT (PUT/POST)
  // ==============================================================

  /// MỞ/ĐÓNG CỬA (Có mật khẩu - Ứng với DoorCommandRequest ở Java)
  static Future<String> sendDoorCommand(String mac, String command, String password) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/devices/door/command'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "macAddress": mac,
          "command": command, // "CMD_DOOR_OPEN" hoặc "CMD_DOOR_CLOSE"
          "password": password
        }),
      );
      return utf8.decode(response.bodyBytes);
    } catch (e) {
      throw Exception('Lỗi điều khiển cửa: $e');
    }
  }

  /// SETUP MÀN HÌNH LCD (Ứng với DisplayConfigRequest ở Java)
  static Future<String> setupLCD(String mac, bool isCustom, String text) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/devices/display'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "macAddress": mac,
          "isCustomMode": isCustom,
          "text": text
        }),
      );
      return utf8.decode(response.bodyBytes);
    } catch (e) {
      throw Exception('Lỗi cài đặt LCD: $e');
    }
  }

  /// BẬT/TẮT LED TRẮNG / BÁO ĐỘNG (Ứng với AlarmCommandRequest ở Java)
  static Future<String> controlAlarmLED(String mac, String command) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/devices/alarm/command'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "macAddress": mac,
          "command": command // "ON" hoặc "OFF"
        }),
      );
      return utf8.decode(response.bodyBytes);
    } catch (e) {
      throw Exception('Lỗi điều khiển LED: $e');
    }
  }

  /// ĐỔI MẬT KHẨU CỬA (Ứng với ChangePinRequest ở Java)
  static Future<String> changePassword(String mac, String oldPin, String newPin) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/devices/password'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "macAddress": mac,
          "oldPin": oldPin,
          "newPin": newPin
        }),
      );
      // Nếu thành công trả về thông báo từ Server
      return utf8.decode(response.bodyBytes);
    } catch (e) {
      throw Exception('Lỗi đổi mật khẩu: $e');
    }
  }

  /// CHẾ ĐỘ KHẨN CẤP (Ứng với EmergencyRequest ở Java)
  static Future<String> setEmergencyMode(String mac, bool isEmergency) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/devices/emergency'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "macAddress": mac,
          "emergency": isEmergency
        }),
      );
      return utf8.decode(response.bodyBytes);
    } catch (e) {
      throw Exception('Lỗi chế độ khẩn cấp: $e');
    }
  }

  /// ĐẢO TRẠNG THÁI CỬA NHANH (API door-toggle)
  static Future<String> toggleDoorQuick(String mac) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/devices/door-toggle?macAddress=$mac'),
      );
      return utf8.decode(response.bodyBytes);
    } catch (e) {
      throw Exception('Lỗi: $e');
    }
  }
  static Future<ChatResponse> sendChatCommand(String mac, String message) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/chatbot/command'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "macAddress": mac,
          "message": message,
        }),
      );

      if (response.statusCode == 200) {
        // Giải mã UTF-8 để bot nói tiếng Việt chuẩn sếp nhé
        return ChatResponse.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      }
      throw Exception('Bot đang bận rồi sếp ơi!');
    } catch (e) {
      throw Exception('Lỗi kết nối Bot: $e');
    }
  }
}
import 'package:dio/dio.dart';
import 'package:fonend_nhug/api/ApiConfig.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DTO/MailSettingsRequest.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DTO/asset_security_status.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DTO/device_extra.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DTO/device_snapshot.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DieuKhien/AlarmCommandRequest.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DieuKhien/DisplayConfigRequest.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DieuKhien/DoorCommandRequest.dart';

import '../coi/BuzzerSystemRequest.dart';
import 'DieuKhien/ChangePinRequest.dart';

class DeviceApi {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "${ApiConfig.baseUrl}/api/devices",
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  /// 🔥 Lấy tất cả thiết bị
  static Future<List<DeviceSnapshot>> getAllDevices() async {
    try {
      final response = await _dio.get("/all");

      final List data = response.data;

      return data.map((e) => DeviceSnapshot.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception("Lỗi API: ${e.message}");
    }
  }

  /// 🔥 Lấy theo MAC
  static Future<DeviceSnapshot> getByMac(String mac) async {
    try {
      final response = await _dio.get("/snapshot/$mac");

      return DeviceSnapshot.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception("Không tìm thấy thiết bị: ${e.message}");
    }
  }

  /// 🔥 Lấy thiết bị mới nhất
  static Future<DeviceSnapshot> getLatestAny() async {
    try {
      final response = await _dio.get("/latest-any");

      return DeviceSnapshot.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception("Lỗi API: ${e.message}");
    }
  }
  /// 🔥 Lấy trạng thái EXTRA (LCD + Alarm)
  static Future<DeviceExtra> getExtra(String mac) async {
    try {
      final response = await _dio.get("/$mac/extra");

      return DeviceExtra.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception("Lỗi lấy extra: ${e.message}");
    }
  }
  /// 🔥 Lấy trạng thái an ninh riêng biệt (Công tắc hành trình)
  static Future<AssetSecurityStatus> getAssetStatus(String mac) async {
    try {
      // Gọi đúng endpoint riêng biệt đã viết ở Backend
      final response = await _dio.get("/asset-security/status/$mac");

      return AssetSecurityStatus.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception("Lỗi lấy trạng thái an ninh tài sản: ${e.message}");
    }
  }
  /// 🚪 Điều khiển Đóng/Mở Cửa
  /// 🚪 Điều khiển Đóng/Mở Cửa
  static Future<String> sendDoorCommand(DoorCommandRequest request) async {
    try {
      final response = await _dio.put("/door/command", data: request.toJson());
      return response.data;
    } on DioException catch (e) {
      // LẤY NỘI DUNG THỰC TẾ TỪ SERVER
      // Nếu server trả về "Mật khẩu sai", nó nằm ở e.response?.data
      String errorMessage = e.response?.data?.toString() ?? e.message ?? "Lỗi không xác định";
      throw Exception(errorMessage);
    }
  }

  /// 🚪 Đảo trạng thái cửa nhanh (Toggle)
  static Future<String> toggleDoor(String mac) async {
    try {
      final response = await _dio.put("/door-toggle", queryParameters: {"macAddress": mac});
      return response.data;
    } on DioException catch (e) {
      throw Exception("Lỗi đảo trạng thái cửa: ${e.message}");
    }
  }

  /// 🚨 Điều khiển Bật/Tắt Báo Động (Đèn 17)
  static Future<String> sendAlarmCommand(AlarmCommandRequest request) async {
    try {
      final response = await _dio.put("/alarm/command", data: request.toJson());
      return response.data;
    } on DioException catch (e) {
      throw Exception("Lỗi gửi lệnh báo động: ${e.message}");
    }
  }

  /// 📺 Cập nhật nội dung LCD
  static Future<String> updateDisplay(DisplayConfigRequest request) async {
    try {
      final response = await _dio.put("/display", data: request.toJson());
      return response.data;
    } on DioException catch (e) {
      throw Exception("Lỗi cập nhật màn hình: ${e.message}");
    }
  }

  /// 🔑 Đổi mật khẩu thiết bị (PIN)
  static Future<String> changePassword(ChangePinRequest request) async {
    try {
      final response = await _dio.put("/password", data: request.toJson());
      return response.data;
    } on DioException catch (e) {
      // Trả về thông báo lỗi cụ thể từ Backend (VD: "Mật khẩu cũ không đúng")
      String msg = e.response?.data ?? e.message;
      throw Exception(msg);
    }
  }
  static Future<String> updateBuzzerSystem(BuzzerSystemRequest request) async {
    try {
      final response = await _dio.put(
          "/buzzer-system",
          data: request.toJson()
      );
      return response.data; // Trả về text: "Hệ thống còi đã chuyển thành: TẮT/BẬT"
    } on DioException catch (e) {
      String errorMessage = e.response?.data?.toString() ?? e.message ?? "Lỗi kết nối hệ thống còi";
      throw Exception(errorMessage);
    }
  }
  /// 🔔 Cập nhật cài đặt thông báo Email (Bật/Tắt cờ gửi Mail)
  static Future<String> updateMailSettings(MailSettingsRequest request) async {
    try {
      final response = await _dio.put(
        "/mail-settings/${request.macAddress}",
        queryParameters: {
          "intruder": request.intruderEnabled,
          "asset": request.assetEnabled,
        },
      );
      return response.data; // Trả về: "Đã cập nhật cài đặt thông báo Email!"
    } on DioException catch (e) {
      String msg = e.response?.data?.toString() ?? "Lỗi cấu hình Email";
      throw Exception(msg);
    }
  }
}
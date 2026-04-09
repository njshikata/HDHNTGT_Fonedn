import 'package:dio/dio.dart';
import 'package:fonend_nhug/api/ApiConfig.dart';
import 'package:fonend_nhug/api/device/ESP_2/DTO/HomeDisplayResponse.dart';
import 'package:fonend_nhug/api/device/ESP_2/DTO/LightCommandRequest.dart';

import 'DTO/HomeSyncRequest.dart';
import 'DTO/OledTextRequest.dart';

class HomeApi {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "${ApiConfig.baseUrl}/api/home", // 🔥 Prefix đúng như Backend đã mở
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  /// 🌡️ ESP32 gửi dữ liệu nhiệt độ/độ ẩm lên
  static Future<String> syncEnvironment(HomeSyncRequest request) async {
    try {
      final response = await _dio.post("/sync", data: request.toJson());
      return response.data;
    } on DioException catch (e) {
      throw Exception("Lỗi Sync môi trường: ${e.message}");
    }
  }

  /// 💡 App Flutter điều khiển Bật/Tắt đèn trắng (Pin 32)
  static Future<String> controlLight(LightCommandRequest request) async {
    try {
      final response = await _dio.put("/light", data: request.toJson());
      return response.data; // Trả về: "Đèn đã chuyển thành: ON/OFF"
    } on DioException catch (e) {
      String msg = e.response?.data?.toString() ?? "Lỗi điều khiển đèn";
      throw Exception(msg);
    }
  }

  /// 📺 Lấy thông tin hiển thị OLED và trạng thái đèn hiện tại
  static Future<HomeDisplayResponse> getDisplayStatus(String mac) async {
    try {
      final response = await _dio.get("/$mac/display");
      return HomeDisplayResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception("Lỗi lấy trạng thái hiển thị: ${e.message}");
    }
  }
  /// 📺 Gửi nội dung văn bản mới lên màn hình OLED (ESP2)
  static Future<String> updateOledText(OledTextRequest request) async {
    try {
      final response = await _dio.put("/oled", data: request.toJson());
      return response.data; // Trả về text: "Đã gửi nội dung lên màn hình OLED thành công!"
    } on DioException catch (e) {
      String msg = e.response?.data?.toString() ?? "Lỗi cập nhật màn hình OLED";
      throw Exception(msg);
    }
  }
}
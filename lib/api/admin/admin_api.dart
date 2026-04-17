import 'package:dio/dio.dart';
import 'package:fonend_nhug/api/ApiConfig.dart';
import 'package:fonend_nhug/api/admin/UserAdminModel.dart';
import 'package:fonend_nhug/api/jwt/token_storage.dart';

class AdminApi {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 5),
  ));

  // Hàm bổ trợ để tự động lấy Token dán vào Header mỗi khi gọi API
  Future<Options> _getHeaders() async {
    String? token = await TokenStorage.getToken();
    return Options(headers: {"Authorization": "Bearer $token"});
  }

  // 1. Lấy danh sách toàn bộ User (Trả về List Model)
  Future<List<UserAdminModel>> getAllUsers() async {
    try {
      final response = await _dio.get("/api/admin/users/all", options: await _getHeaders());
      if (response.statusCode == 200) {
        List data = response.data;
        return data.map((json) => UserAdminModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("Lỗi load danh sách: $e");
      return [];
    }
  }

  // 2. Cập nhật quyền nhận Mail (Sử dụng QueryParameters cho @RequestParam bên Java)
  Future<bool> updateMailPermissions(int userId, bool intruder, bool asset, bool door) async {
    try {
      final response = await _dio.put(
        "/api/admin/users/permissions/$userId",
        // 💡 GỬI ĐỦ 3 THAM SỐ
        queryParameters: {"intruder": intruder, "asset": asset, "door": door},
        options: await _getHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // 3. Khóa/Mở khóa User
  Future<bool> toggleUserStatus(int userId) async {
    try {
      final response = await _dio.put("/api/admin/users/toggle-status/$userId", options: await _getHeaders());
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // 4. Xóa User
  Future<bool> deleteUser(int userId) async {
    try {
      final response = await _dio.delete("/api/admin/users/delete/$userId", options: await _getHeaders());
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
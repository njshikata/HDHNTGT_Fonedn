import 'package:dio/dio.dart'; // <--- QUAN TRỌNG: Thêm dòng này để hết lỗi 'Dio'
import 'package:fonend_nhug/api/ApiConfig.dart';
import 'package:fonend_nhug/api/jwt/token_storage.dart';
import 'package:fonend_nhug/api/login_register/auth_models.dart';

class AuthApi { // Đổi tên class có đuôi _api
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 5),
  ));

  // Đổi tên hàm có đuôi _api
  Future<String> registerApi(RegisterRequest request) async {
    try {
      final response = await _dio.post("/api/auth/register", data: request.toJson());
      return response.data.toString();
    } on DioException catch (e) {
      // Dùng 'on DioException' thì biến 'e' mới có thuộc tính '.response'
      return e.response?.data.toString() ?? "Lỗi đăng ký";
    }
  }

  // Đổi tên hàm có đuôi _api
  Future<bool> loginApi(String user, String pass) async {
    try {
      final response = await _dio.post("/api/auth/login",
          data: LoginRequest(username: user, password: pass).toJson()
      );

      if (response.statusCode == 200) {
        AuthResponse authData = AuthResponse.fromJson(response.data);
        await TokenStorage.saveAuth(authData);
        return true;
      }
      return false;
    } on DioException catch (e) {
      // Sửa lỗi: e.response?.data sẽ hoạt động vì e đã là DioException
      print("Login Error: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Lỗi hệ thống khác: $e");
      return false;
    }
  }
  // --- ĐĂNG XUẤT (BỔ SUNG) ---
  Future<void> logoutApi() async {
    // Gọi hàm xóa sạch bộ nhớ trong TokenStorage
    await TokenStorage.logout();
    print("Đã đăng xuất và xóa Token thành công");
  }
  Future<List<String>> getUserRoles() async {
    // Logic đọc Token từ SharedPreferences/SecureStorage
    // Sau đó giải mã JWT hoặc lấy từ UserInfo đã lưu lúc Login
    final roles = await TokenStorage.getRoles();
    return roles ?? ["USER"];
  }
}
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fonend_nhug/api/login_register/auth_models.dart';

class TokenStorage {
  static const _secure = FlutterSecureStorage();

  // 🔥 SAVE
  static Future<void> saveAuth(AuthResponse data) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt', data.token);
      await prefs.setStringList('roles', data.roles);
    } else {
      await _secure.write(key: 'jwt', value: data.token);
      await _secure.write(key: 'roles', value: data.roles.join(','));
    }
  }

  // 🔥 GET TOKEN
  static Future<String?> getToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('jwt');
    } else {
      return await _secure.read(key: 'jwt');
    }
  }

  // 🔥 LOGOUT
  static Future<void> logout() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } else {
      await _secure.deleteAll();
    }
  }
  // TokenStorage.dart

  // 🔥 THÊM HÀM NÀY VÀO TRONG CLASS TokenStorage
  static Future<List<String>?> getRoles() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList('roles');
    } else {
      String? rolesStr = await _secure.read(key: 'roles');
      if (rolesStr != null && rolesStr.isNotEmpty) {
        // Biến chuỗi "ADMIN,USER" thành danh sách ["ADMIN", "USER"]
        return rolesStr.split(',');
      }
      return null;
    }
  }
}
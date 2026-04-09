import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    // 1. Kiểm tra nếu là môi trường WEB
    if (kIsWeb) {
      return "http://172.16.181.125:8080";
    }

    // 2. Kiểm tra nếu đang chạy ở chế độ RELEASE (Khi build thành file APK/EXE/APP thật)
    // Bạn có thể thay địa chỉ IP server thật của bạn ở đây
    if (kReleaseMode) {
      return "https://api.yourdomain.com";
    }

    // 3. Kiểm tra môi trường Mobile/Desktop khi đang DEBUG (Local)
    if (Platform.isAndroid) {
      // 10.0.2.2 là địa chỉ đặc biệt để Android Emulator truy cập vào localhost của máy tính
      // Nếu bạn dùng máy thật, hãy đổi thành IP LAN của máy tính (VD: 192.168.1.5)
      return "http://172.16.181.125:8080";
    }

    // Cho iOS Simulator, Windows, macOS, Linux
    return "http://172.16.181.125:8080";
  }
}
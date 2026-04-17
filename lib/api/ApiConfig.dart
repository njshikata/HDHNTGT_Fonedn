import 'package:flutter/foundation.dart';

class ApiConfig {
  // IP VPS của bạn
  static const String _vpsIp = "192.168.16.100";
  static const String _port = "8080";

  static String get baseUrl {
    // 1. Kiểm tra nếu là môi trường WEB
    if (kIsWeb) {
      return "http://$_vpsIp:$_port";
    }

    // 2. Kiểm tra các nền tảng khác (Android, iOS, Windows, macOS)
    // kReleaseMode giúp tự động chuyển IP khi bạn build file thật
    if (kReleaseMode) {
      return "http://$_vpsIp:$_port";
    }

    // 3. Nếu đang DEBUG ở máy local
    // Mẹo: Với Android Emulator dùng 10.0.2.2, nhưng vì bạn chạy Backend trên VPS
    // nên dùng thẳng IP VPS cho tất cả là tiện nhất.
    return "http://$_vpsIp:$_port";
  }
}
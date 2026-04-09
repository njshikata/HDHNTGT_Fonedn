class ValueMapper {
  // 🌡 Nhiệt độ
  static String temp(String? value) {
    if (value == null || value.contains("nan")) return "--";
    final parts = value.split(",");
    return parts.isNotEmpty
        ? parts[0].replaceAll("C", "").trim()
        : "--";
  }

  // 🚪 Cửa
  static String door(String? value) {
    switch (value) {
      case "OPEN":
        return "Mở";
      case "CLOSED":
        return "Đóng";
      default:
        return "--";
    }
  }

  // 🚨 LED / Alarm
  static String alarm(String? value) {
    switch (value) {
      case "ON":
        return "Bật";
      case "OFF":
        return "Tắt";
      default:
        return "--";
    }
  }

  // 🏃 Motion
  static String motion(String? value) {
    switch (value) {
      case "INTRUDER!":
        return "Có xâm nhập";
      case "SAFE":
        return "An toàn";
      default:
        return "--";
    }
  }
  static String asset(String? value) {
    switch (value) {
      case "SECURED":
        return "Đồ Vật Vẫn Còn";    // Ngắn gọn cho "Vẫn ở vị trí cũ"
      case "STOLEN!!!":
        return "Đã Bị Trộm";  // Ngắn gọn cho "Đã dời khỏi vị trí"
      default:
        return "--";
    }
  }
}
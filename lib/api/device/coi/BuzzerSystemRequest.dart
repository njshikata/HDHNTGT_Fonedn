class BuzzerSystemRequest {
  final String macAddress;
  final bool enabled; // true: Bật quyền dùng còi, false: Tắt (Chế độ im lặng)

  BuzzerSystemRequest({
    required this.macAddress,
    required this.enabled,
  });

  Map<String, dynamic> toJson() {
    return {
      "macAddress": macAddress,
      "enabled": enabled,
    };
  }
}
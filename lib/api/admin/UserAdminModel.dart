class UserAdminModel {
  final int id;
  final String username;
  final String fullName;
  final String gmail;
  final bool enabled;
  final List<String> roles;
  final bool isIntruderMailEnabled;
  final bool isAssetMailEnabled;
  final bool isDoorMailEnabled; // 💡 THÊM QUYỀN THỨ 3

  UserAdminModel({
    required this.id, required this.username, required this.fullName,
    required this.gmail, required this.enabled, required this.roles,
    required this.isIntruderMailEnabled,
    required this.isAssetMailEnabled,
    required this.isDoorMailEnabled, // 💡 CẬP NHẬT CONSTRUCTOR
  });

  factory UserAdminModel.fromJson(Map<String, dynamic> json) {
    return UserAdminModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? '',
      gmail: json['gmail'] ?? '',
      enabled: json['enabled'] ?? false,
      roles: List<String>.from(json['roles'] ?? []),
      isIntruderMailEnabled: json['isIntruderMailEnabled'] ?? false,
      isAssetMailEnabled: json['isAssetMailEnabled'] ?? false,
      isDoorMailEnabled: json['isDoorMailEnabled'] ?? false, // 💡 MAP JSON
    );
  }
}
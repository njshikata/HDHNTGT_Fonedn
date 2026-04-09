// DTO cho Đăng ký
class RegisterRequest {
  final String username;
  final String password;
  final String fullName;
  final String gmail;

  RegisterRequest({required this.username, required this.password, required this.fullName, required this.gmail});

  Map<String, dynamic> toJson() => {
    "username": username, "password": password, "fullName": fullName, "gmail": gmail,
  };
}

// DTO cho Đăng nhập
class LoginRequest {
  final String username;
  final String password;

  LoginRequest({required this.username, required this.password});

  Map<String, dynamic> toJson() => {"username": username, "password": password};
}

// DTO nhận kết quả từ AuthResponse.java
class AuthResponse {
  final String token;
  final int id;
  final String username;
  final List<String> roles;

  AuthResponse({required this.token, required this.id, required this.username, required this.roles});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'],
      id: json['id'],
      username: json['username'],
      roles: List<String>.from(json['roles']),
    );
  }
}
class ChatRequest {
  final String macAddress;
  final String message;
  final String? password; // Có thể null nếu sếp không dùng đến

  ChatRequest({
    required this.macAddress,
    required this.message,
    this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'macAddress': macAddress,
      'message': message,
      'password': password,
    };
  }
}
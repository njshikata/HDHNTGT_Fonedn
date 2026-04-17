// file: chatbot_model.dart

class ChatRequest {
  final String macAddress;
  final String message;

  ChatRequest({required this.macAddress, required this.message});

  Map<String, dynamic> toJson() => {
    'macAddress': macAddress,
    'message': message,
  };
}

class ChatResponse {
  final String botResponse;
  final String actionStatus;
  final String detectedIntent;

  ChatResponse({
    required this.botResponse,
    required this.actionStatus,
    required this.detectedIntent
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      botResponse: json['botResponse'] ?? '',
      actionStatus: json['actionStatus'] ?? '',
      detectedIntent: json['detectedIntent'] ?? '',
    );
  }
}

// Model để hiển thị tin nhắn trên giao diện
class ChatMessage {
  final String text;
  final bool isMe;
  final DateTime time;

  ChatMessage({required this.text, required this.isMe, required this.time});
}
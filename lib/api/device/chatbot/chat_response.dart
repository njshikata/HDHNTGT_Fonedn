class ChatResponse {
  final String botResponse;
  final String actionStatus;
  final String detectedIntent;

  ChatResponse({
    required this.botResponse,
    required this.actionStatus,
    required this.detectedIntent,
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      botResponse: json['botResponse'] ?? '',
      actionStatus: json['actionStatus'] ?? '',
      detectedIntent: json['detectedIntent'] ?? '',
    );
  }
}
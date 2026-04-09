class HomeDisplayResponse {
  final String text;
  final String lightStatus;

  HomeDisplayResponse({required this.text, required this.lightStatus});

  factory HomeDisplayResponse.fromJson(Map<String, dynamic> json) {
    return HomeDisplayResponse(
      text: json['text'] ?? "",
      lightStatus: json['lightStatus'] ?? "OFF",
    );
  }
}
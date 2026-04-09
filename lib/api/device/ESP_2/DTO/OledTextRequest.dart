class OledTextRequest {
  final String macAddress;
  final String text;

  OledTextRequest({
    required this.macAddress,
    required this.text,
  });

  Map<String, dynamic> toJson() => {
    "macAddress": macAddress,
    "text": text,
  };
}
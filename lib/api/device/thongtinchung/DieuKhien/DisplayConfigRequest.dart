class DisplayConfigRequest {
  final String macAddress;
  final bool isCustomMode;
  final String text;

  DisplayConfigRequest({
    required this.macAddress,
    required this.isCustomMode,
    required this.text,
  });

  Map<String, dynamic> toJson() => {
    "macAddress": macAddress,
    "isCustomMode": isCustomMode,
    "text": text,
  };
}
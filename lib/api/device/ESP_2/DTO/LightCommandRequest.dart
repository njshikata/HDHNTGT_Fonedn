class LightCommandRequest {
  final String macAddress;
  final String command; // "ON" hoặc "OFF"

  LightCommandRequest({required this.macAddress, required this.command});

  Map<String, dynamic> toJson() => {
    "macAddress": macAddress,
    "command": command,
  };
}
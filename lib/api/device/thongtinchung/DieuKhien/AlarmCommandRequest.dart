class AlarmCommandRequest {
  final String macAddress;
  final String command; // "ON" hoặc "OFF"

  AlarmCommandRequest({required this.macAddress, required this.command});

  Map<String, dynamic> toJson() => {
    "macAddress": macAddress,
    "command": command,
  };
}
class DoorCommandRequest {
  final String macAddress;
  final String command;
  final String? password; // Thêm trường này

  DoorCommandRequest({
    required this.macAddress,
    required this.command,
    this.password,
  });

  Map<String, dynamic> toJson() => {
    "macAddress": macAddress,
    "command": command,
    "password": password, // Thêm vào JSON
  };
}
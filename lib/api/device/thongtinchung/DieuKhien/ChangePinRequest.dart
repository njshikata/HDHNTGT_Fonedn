class ChangePinRequest {
  final String macAddress;
  final String oldPin;
  final String newPin;

  ChangePinRequest({
    required this.macAddress,
    required this.oldPin,
    required this.newPin
  });

  Map<String, dynamic> toJson() => {
    "macAddress": macAddress,
    "oldPin": oldPin,
    "newPin": newPin,
  };
}
class HomeSyncRequest {
  final String macAddress;
  final double temperature;
  final double humidity;

  HomeSyncRequest({
    required this.macAddress,
    required this.temperature,
    required this.humidity,
  });

  Map<String, dynamic> toJson() => {
    "macAddress": macAddress,
    "temperature": temperature,
    "humidity": humidity,
  };
}
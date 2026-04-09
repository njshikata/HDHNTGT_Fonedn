class DeviceLogResponse {
  final String componentName;
  final String latestValue;
  final DateTime? lastUpdated;
  final bool isAlarm;

  DeviceLogResponse({
    required this.componentName,
    required this.latestValue,
    required this.lastUpdated,
    required this.isAlarm,
  });

  factory DeviceLogResponse.fromJson(Map<String, dynamic> json) {
    return DeviceLogResponse(
      componentName: json['componentName'] ?? '',
      latestValue: json['latestValue'] ?? '',
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : null,
      isAlarm: json['isAlarm'] ?? false,
    );
  }
}
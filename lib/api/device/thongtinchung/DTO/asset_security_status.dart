class AssetSecurityStatus {
  final String macAddress;
  final String assetStatus;  // "SECURED" hoặc "STOLEN!!!"
  final bool alertActive;    // Trạng thái còi báo động (true/false)
  final String timestamp;

  AssetSecurityStatus({
    required this.macAddress,
    required this.assetStatus,
    required this.alertActive,
    required this.timestamp,
  });

  // Chuyển từ JSON sang Object
  factory AssetSecurityStatus.fromJson(Map<String, dynamic> json) {
    return AssetSecurityStatus(
      macAddress: json['macAddress'] ?? '',
      assetStatus: json['assetStatus'] ?? 'UNKNOWN',
      alertActive: json['alertActive'] ?? false,
      timestamp: json['timestamp'] ?? '',
    );
  }
}
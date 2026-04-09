class MailSettingsRequest {
  final String macAddress;
  final bool intruderEnabled;
  final bool assetEnabled;

  MailSettingsRequest({
    required this.macAddress,
    required this.intruderEnabled,
    required this.assetEnabled,
  });

  Map<String, dynamic> toJson() => {
    "macAddress": macAddress,
    "intruder": intruderEnabled,
    "asset": assetEnabled,
  };
}
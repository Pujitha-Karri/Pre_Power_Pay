class BescomAccount {
  final String caNumber; // Unique BESCOM Consumer Account Number
  final String meterNumber; // Individual Meter Number
  final String flatNumber;
  final String buildingId;
  final String tariffType; // Domestic, Commercial, Industrial
  final double currentBalance; // Balance in Rupees
  final double currentUnits; // Balance in kWh
  final double lastReading;

  BescomAccount({
    required this.caNumber,
    required this.meterNumber,
    required this.flatNumber,
    required this.buildingId,
    required this.tariffType,
    required this.currentBalance,
    required this.currentUnits,
    required this.lastReading,
  });

  factory BescomAccount.fromJson(Map<String, dynamic> json) {
    return BescomAccount(
      caNumber: json['caNumber'] ?? '',
      meterNumber: json['meterNumber'] ?? '',
      flatNumber: json['flatNumber'] ?? '',
      buildingId: json['buildingId'] ?? '',
      tariffType: json['tariffType'] ?? 'Domestic',
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      currentUnits: (json['currentUnits'] ?? 0).toDouble(),
      lastReading: (json['lastReading'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'caNumber': caNumber,
      'meterNumber': meterNumber,
      'flatNumber': flatNumber,
      'buildingId': buildingId,
      'tariffType': tariffType,
      'currentBalance': currentBalance,
      'currentUnits': currentUnits,
      'lastReading': lastReading,
    };
  }
}
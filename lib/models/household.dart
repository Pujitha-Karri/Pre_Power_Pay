import 'package:cloud_firestore/cloud_firestore.dart';

class Household {
  final String id;
  final String userId;
  final String buildingId;
  final String flatNumber;
  final String meterNumber;
  final String caNumber;
  final double connectedLoadKW;
  final String tariffType;
  final double currentBalance;
  final double currentBalanceKWh;
  final double lastReading;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Household({
    required this.id,
    required this.userId,
    required this.buildingId,
    required this.flatNumber,
    required this.meterNumber,
    required this.caNumber,
    required this.connectedLoadKW,
    required this.tariffType,
    required this.currentBalance,
    required this.currentBalanceKWh,
    required this.lastReading,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Household.fromJson(Map<String, dynamic> json, String id) {
    return Household(
      id: id,
      userId: json['userId'] ?? '',
      buildingId: json['buildingId'] ?? '',
      flatNumber: json['flatNumber'] ?? '',
      meterNumber: json['meterNumber'] ?? '',
      caNumber: json['caNumber'] ?? '',
      connectedLoadKW: (json['connectedLoadKW'] ?? 0).toDouble(),
      tariffType: json['tariffType'] ?? 'Domestic',
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      currentBalanceKWh: (json['currentBalanceKWh'] ?? 0).toDouble(),
      lastReading: (json['lastReading'] ?? 0).toDouble(),
      isActive: json['isActive'] ?? true,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'buildingId': buildingId,
      'flatNumber': flatNumber,
      'meterNumber': meterNumber,
      'caNumber': caNumber,
      'connectedLoadKW': connectedLoadKW,
      'tariffType': tariffType,
      'currentBalance': currentBalance,
      'currentBalanceKWh': currentBalanceKWh,
      'lastReading': lastReading,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
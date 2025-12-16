import 'package:cloud_firestore/cloud_firestore.dart';

class Transaction {
  final String id;
  final String transactionId;
  final String householdId;
  final String userId;
  final String type;
  final double amount;
  final double units;
  final String paymentMethod;
  final String paymentId;
  final String status;
  final double balanceBefore;
  final double balanceAfter;
  final String description;
  final DateTime timestamp;

  Transaction({
    required this.id,
    required this.transactionId,
    required this.householdId,
    required this.userId,
    required this.type,
    required this.amount,
    required this.units,
    required this.paymentMethod,
    required this.paymentId,
    required this.status,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.description,
    required this.timestamp,
  });

  factory Transaction.fromJson(Map<String, dynamic> json, String id) {
    return Transaction(
      id: id,
      transactionId: json['transactionId'] ?? '',
      householdId: json['householdId'] ?? '',
      userId: json['userId'] ?? '',
      type: json['type'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      units: (json['units'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? '',
      paymentId: json['paymentId'] ?? '',
      status: json['status'] ?? '',
      balanceBefore: (json['balanceBefore'] ?? 0).toDouble(),
      balanceAfter: (json['balanceAfter'] ?? 0).toDouble(),
      description: json['description'] ?? '',
      timestamp: (json['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transactionId': transactionId,
      'householdId': householdId,
      'userId': userId,
      'type': type,
      'amount': amount,
      'units': units,
      'paymentMethod': paymentMethod,
      'paymentId': paymentId,
      'status': status,
      'balanceBefore': balanceBefore,
      'balanceAfter': balanceAfter,
      'description': description,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
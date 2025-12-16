import 'package:cloud_firestore/cloud_firestore.dart';

class RechargePack {
  final String id;
  final String name;
  final double units;
  final double pricePerUnit;
  final double totalPrice;
  final double discount;
  final bool isActive;
  final int displayOrder;

  RechargePack({
    required this.id,
    required this.name,
    required this.units,
    required this.pricePerUnit,
    required this.totalPrice,
    required this.discount,
    required this.isActive,
    required this.displayOrder,
  });

  factory RechargePack.fromJson(Map<String, dynamic> json, String id) {
    return RechargePack(
      id: id,
      name: json['name'] ?? '',
      units: (json['units'] ?? 0).toDouble(),
      pricePerUnit: (json['pricePerUnit'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      isActive: json['isActive'] ?? true,
      displayOrder: json['displayOrder'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'units': units,
      'pricePerUnit': pricePerUnit,
      'totalPrice': totalPrice,
      'discount': discount,
      'isActive': isActive,
      'displayOrder': displayOrder,
    };
  }
}

class RechargePackService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all active recharge packs
  Future<List<RechargePack>> getActiveRechargePacks() async {
    QuerySnapshot snapshot = await _firestore
        .collection('recharge_packs')
        .where('isActive', isEqualTo: true)
        .orderBy('displayOrder')
        .get();

    return snapshot.docs.map((doc) {
      return RechargePack.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }

  // Get recharge pack by ID
  Future<RechargePack?> getRechargePackById(String packId) async {
    DocumentSnapshot doc = await _firestore.collection('recharge_packs').doc(packId).get();
    
    if (doc.exists) {
      return RechargePack.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }
    
    return null;
  }

  // Create recharge pack
  Future<String> createRechargePack(RechargePack pack) async {
    DocumentReference docRef = await _firestore.collection('recharge_packs').add(pack.toJson());
    return docRef.id;
  }

  // Update recharge pack
  Future<void> updateRechargePack(String packId, RechargePack pack) async {
    await _firestore.collection('recharge_packs').doc(packId).update(pack.toJson());
  }

  // Delete recharge pack
  Future<void> deleteRechargePack(String packId) async {
    await _firestore.collection('recharge_packs').doc(packId).delete();
  }
}
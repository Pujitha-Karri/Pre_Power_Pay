import 'package:cloud_firestore/cloud_firestore.dart';

class TariffSlab {
  final double min;
  final double max;
  final double rate;

  TariffSlab({
    required this.min,
    required this.max,
    required this.rate,
  });

  factory TariffSlab.fromJson(Map<String, dynamic> json) {
    return TariffSlab(
      min: (json['min'] ?? 0).toDouble(),
      max: (json['max'] ?? 0).toDouble(),
      rate: (json['rate'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'min': min,
      'max': max,
      'rate': rate,
    };
  }
}

class TariffProfile {
  final String id;
  final String name;
  final String type;
  final DateTime effectiveFrom;
  final DateTime effectiveTo;
  final double fixedCharge;
  final double electricityDutyPercent;
  final List<TariffSlab> slabs;
  final bool isActive;
  final DateTime createdAt;

  TariffProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.effectiveFrom,
    required this.effectiveTo,
    required this.fixedCharge,
    required this.electricityDutyPercent,
    required this.slabs,
    required this.isActive,
    required this.createdAt,
  });

  factory TariffProfile.fromJson(Map<String, dynamic> json, String id) {
    List<TariffSlab> slabs = [];
    if (json['slabs'] != null) {
      slabs = (json['slabs'] as List)
          .map((slab) => TariffSlab.fromJson(slab as Map<String, dynamic>))
          .toList();
    }

    return TariffProfile(
      id: id,
      name: json['name'] ?? '',
      type: json['type'] ?? 'Domestic',
      effectiveFrom: (json['effectiveFrom'] as Timestamp).toDate(),
      effectiveTo: (json['effectiveTo'] as Timestamp).toDate(),
      fixedCharge: (json['fixedCharge'] ?? 0).toDouble(),
      electricityDutyPercent: (json['electricityDutyPercent'] ?? 0).toDouble(),
      slabs: slabs,
      isActive: json['isActive'] ?? true,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'effectiveFrom': Timestamp.fromDate(effectiveFrom),
      'effectiveTo': Timestamp.fromDate(effectiveTo),
      'fixedCharge': fixedCharge,
      'electricityDutyPercent': electricityDutyPercent,
      'slabs': slabs.map((slab) => slab.toJson()).toList(),
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class TariffService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get active tariff profile by type
  Future<TariffProfile?> getActiveTariffProfile(String type) async {
    QuerySnapshot snapshot = await _firestore
        .collection('tariff_profiles')
        .where('type', isEqualTo: type)
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      DocumentSnapshot doc = snapshot.docs.first;
      return TariffProfile.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }

    return null;
  }

  // Get tariff profile by ID
  Future<TariffProfile?> getTariffProfileById(String profileId) async {
    DocumentSnapshot doc = await _firestore.collection('tariff_profiles').doc(profileId).get();
    
    if (doc.exists) {
      return TariffProfile.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }
    
    return null;
  }

  // Calculate bill based on tariff profile
  Map<String, dynamic> calculateBill({
    required double units,
    required TariffProfile tariff,
  }) {
    // Calculate energy charge slab-wise
    double energyCharge = 0;
    double remainingUnits = units;
    List<Map<String, dynamic>> slabBreakdown = [];

    for (var slab in tariff.slabs) {
      if (remainingUnits <= 0) break;

      double slabUnits = 0;
      if (units <= slab.max) {
        slabUnits = remainingUnits;
      } else {
        slabUnits = slab.max - slab.min + 1;
      }

      if (slabUnits > 0) {
        double slabAmount = slabUnits * slab.rate;
        energyCharge += slabAmount;
        remainingUnits -= slabUnits;

        slabBreakdown.add({
          'slabName': '${slab.min.toInt()}-${slab.max.toInt()} units',
          'units': slabUnits,
          'rate': slab.rate,
          'amount': slabAmount,
        });
      }
    }

    // Calculate duty
    double electricityDuty = (energyCharge + tariff.fixedCharge) * (tariff.electricityDutyPercent / 100);

    // Calculate total
    double totalBill = energyCharge + tariff.fixedCharge + electricityDuty;

    return {
      'unitsConsumed': units,
      'energyCharge': energyCharge,
      'fixedCharge': tariff.fixedCharge,
      'electricityDuty': electricityDuty,
      'totalBill': totalBill,
      'slabBreakdown': slabBreakdown,
      'tariffProfileId': tariff.id,
    };
  }
}
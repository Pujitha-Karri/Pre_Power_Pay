import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:math';

// Model classes for tariff and billing
class TariffSlab {
  final double? upto;
  final double rate;

  TariffSlab({required this.upto, required this.rate});

  factory TariffSlab.fromJson(Map<String, dynamic> json) {
    return TariffSlab(
      upto: json['upto'] is num ? json['upto'].toDouble() : null,
      rate: (json['rate'] as num).toDouble(),
    );
  }
}

class TariffCategory {
  final String id;
  final String name;
  final String effectiveFrom;
  final String category;
  final List<TariffSlab> slabs;
  final double fixedCharge;
  final double electricityDutyPercent;
  final double facPercent;
  final double meterRent;
  final double gstPercent;

  TariffCategory({
    required this.id,
    required this.name,
    required this.effectiveFrom,
    required this.category,
    required this.slabs,
    required this.fixedCharge,
    required this.electricityDutyPercent,
    required this.facPercent,
    required this.meterRent,
    required this.gstPercent,
  });

  factory TariffCategory.fromJson(Map<String, dynamic> json) {
    return TariffCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      effectiveFrom: json['effectiveFrom'] as String,
      category: json['category'] as String,
      slabs: (json['slabs'] as List)
          .map((e) => TariffSlab.fromJson(e as Map<String, dynamic>))
          .toList(),
      fixedCharge: (json['fixedCharge'] as num).toDouble(),
      electricityDutyPercent: (json['electricityDutyPercent'] as num).toDouble(),
      facPercent: (json['facPercent'] as num).toDouble(),
      meterRent: (json['meterRent'] as num).toDouble(),
      gstPercent: (json['gstPercent'] as num).toDouble(),
    );
  }
}

class SlabBreakdown {
  final int from;
  final int to;
  final double units;
  final double rate;
  final double amount;

  SlabBreakdown({
    required this.from,
    required this.to,
    required this.units,
    required this.rate,
    required this.amount,
  });
}

class BillResult {
  final String category;
  final double units;
  final List<SlabBreakdown> slabBreakdown;
  final double energyCharges;
  final double fixedCharges;
  final double meterRent;
  final double electricityDuty;
  final double fppac;
  final double gst;
  final double totalPayable;

  BillResult({
    required this.category,
    required this.units,
    required this.slabBreakdown,
    required this.energyCharges,
    required this.fixedCharges,
    required this.meterRent,
    required this.electricityDuty,
    required this.fppac,
    required this.gst,
    required this.totalPayable,
  });
}

class BillingService {
  static Future<Map<String, TariffCategory>> loadAllTariffs() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/tariffs/bescom_tariffs.json');
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      
      Map<String, TariffCategory> tariffs = {};
      jsonMap.forEach((key, value) {
        tariffs[key] = TariffCategory.fromJson(Map<String, dynamic>.from(value));
      });
      
      return tariffs;
    } catch (e) {
      print('Error loading tariffs: $e');
      return {};
    }
  }

  static Future<TariffCategory?> getTariffByCategory(String category) async {
    final tariffs = await loadAllTariffs();
    return tariffs[category.toLowerCase()];
  }

  static double calculateMonthlyUnits(double previousReading, double currentReading) {
    return max(0, currentReading - previousReading);
  }

  static BillResult calculateBillForCategory(TariffCategory tariff, double units) {
    // Calculate energy charges using slab-wise calculation
    List<SlabBreakdown> slabBreakdown = [];
    double energyCharges = 0.0;
    double remainingUnits = units;
    int previousLimit = 0;

    for (int i = 0; i < tariff.slabs.length; i++) {
      final slab = tariff.slabs[i];
      final currentLimit = slab.upto?.toInt() ?? (previousLimit + remainingUnits.toInt() + 1);
      final slabUnits = min(remainingUnits, (currentLimit - previousLimit).toDouble());
      
      if (slabUnits > 0) {
        final amount = slabUnits * slab.rate;
        energyCharges += amount;
        
        slabBreakdown.add(SlabBreakdown(
          from: previousLimit + 1,
          to: previousLimit + slabUnits.toInt(),
          units: slabUnits,
          rate: slab.rate,
          amount: amount,
        ));
        
        remainingUnits -= slabUnits;
        previousLimit = currentLimit;
      }
      
      if (remainingUnits <= 0) break;
    }

    // Calculate other charges
    final fixedCharges = tariff.fixedCharge;
    final meterRent = tariff.meterRent;
    final subtotalBeforeDuty = energyCharges + fixedCharges + meterRent;
    
    // Electricity duty (applied on energy + fixed charges + meter rent)
    final electricityDuty = subtotalBeforeDuty * (tariff.electricityDutyPercent / 100);
    
    // FPPAC/FAC (applied on energy charges only)
    final fppac = energyCharges * (tariff.facPercent / 100);
    
    final subtotalBeforeGST = subtotalBeforeDuty + electricityDuty + fppac;
    
    // GST (applied on commercial categories only)
    final gst = tariff.gstPercent > 0 
        ? subtotalBeforeGST * (tariff.gstPercent / 100)
        : 0.0;
    
    final totalPayable = subtotalBeforeGST + gst;

    return BillResult(
      category: tariff.category,
      units: units,
      slabBreakdown: slabBreakdown,
      energyCharges: double.parse(energyCharges.toStringAsFixed(2)),
      fixedCharges: double.parse(fixedCharges.toStringAsFixed(2)),
      meterRent: double.parse(meterRent.toStringAsFixed(2)),
      electricityDuty: double.parse(electricityDuty.toStringAsFixed(2)),
      fppac: double.parse(fppac.toStringAsFixed(2)),
      gst: double.parse(gst.toStringAsFixed(2)),
      totalPayable: double.parse(totalPayable.toStringAsFixed(2)),
    );
  }

  // Generate a 16-digit prepaid token
  static String generatePrepaidToken() {
    final random = Random();
    final digits = List.generate(16, (index) => random.nextInt(10));
    return digits.join();
  }
}
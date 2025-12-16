import '../services/mock_data_service.dart';

class MockTariffService {
  // Get tariff profile by type from mock data
  Map<String, dynamic>? getTariffProfileByType(String type) {
    try {
      return MockDataService.mockTariffProfiles.firstWhere(
        (profile) => profile['type'].toLowerCase() == type.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  // Calculate bill based on tariff profile using mock data
  Map<String, dynamic> calculateBill({
    required double units,
    required String tariffType,
  }) {
    // Get tariff profile
    final tariffProfile = getTariffProfileByType(tariffType);
    
    if (tariffProfile == null) {
      throw Exception('Tariff profile not found for type: $tariffType');
    }

    double fixedCharge = tariffProfile['fixedCharge'].toDouble();
    double dutyPercent = tariffProfile['electricityDutyPercent'].toDouble();
    List<dynamic> slabs = tariffProfile['slabs'];

    // Calculate energy charge slab-wise
    double energyCharge = 0;
    double remainingUnits = units;
    List<Map<String, dynamic>> slabBreakdown = [];

    for (var slab in slabs) {
      double min = slab['min'].toDouble();
      double max = slab['max'].toDouble();
      double rate = slab['rate'].toDouble();

      if (remainingUnits <= 0) break;

      double slabUnits = 0;
      if (units <= max) {
        slabUnits = remainingUnits;
      } else {
        slabUnits = max - min + 1;
      }

      if (slabUnits > 0) {
        double slabAmount = slabUnits * rate;
        energyCharge += slabAmount;
        remainingUnits -= slabUnits;

        slabBreakdown.add({
          'slabName': '${min.toInt()}-${max.toInt()} units',
          'units': slabUnits,
          'rate': rate,
          'amount': slabAmount,
        });
      }
    }

    // Calculate duty
    double electricityDuty = (energyCharge + fixedCharge) * (dutyPercent / 100);

    // Calculate total
    double totalBill = energyCharge + fixedCharge + electricityDuty;

    return {
      'unitsConsumed': units,
      'energyCharge': energyCharge,
      'fixedCharge': fixedCharge,
      'electricityDuty': electricityDuty,
      'totalBill': totalBill,
      'slabBreakdown': slabBreakdown,
      'tariffProfileId': tariffProfile['id'],
      'tariffProfileName': tariffProfile['name'],
    };
  }

  // Get all available tariff types for filtering
  List<String> getAvailableTariffTypes() {
    return MockDataService.mockTariffProfiles
        .map((profile) => profile['type'] as String)
        .toSet()
        .toList();
  }
}
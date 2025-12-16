import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreInitializer {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  /// Initialize Firestore with sample data for development/testing
  static Future<void> initializeSampleData() async {
    print('Initializing Firestore with sample data...');
    
    try {
      // Check if we already have data to avoid duplication
      final tariffSnapshot = await _firestore.collection('tariff_profiles').limit(1).get();
      if (tariffSnapshot.docs.isNotEmpty) {
        print('Firestore already initialized with data. Skipping initialization.');
        return;
      }
      
      // Create sample tariff profiles
      await _createTariffProfiles();
      
      // Create sample recharge packs
      await _createRechargePacks();
      
      print('Firestore initialization completed successfully!');
    } catch (e) {
      print('Error initializing Firestore: $e');
      rethrow;
    }
  }
  
  /// Create sample tariff profiles for BESCOM
  static Future<void> _createTariffProfiles() async {
    print('Creating tariff profiles...');
    
    final tariffProfiles = [
      {
        'profileId': 'bescom_domestic_2024',
        'name': 'BESCOM Domestic 2024-25',
        'type': 'Domestic',
        'effectiveFrom': Timestamp.fromDate(DateTime(2024, 4, 1)),
        'effectiveTo': Timestamp.fromDate(DateTime(2025, 3, 31)),
        'fixedCharge': 100.0,
        'electricityDutyPercent': 10.0,
        'slabs': [
          {'min': 0, 'max': 50, 'rate': 3.75},
          {'min': 51, 'max': 100, 'rate': 5.20},
          {'min': 101, 'max': 200, 'rate': 7.20},
          {'min': 201, 'max': 999999, 'rate': 8.50},
        ],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'profileId': 'bescom_commercial_2024',
        'name': 'BESCOM Commercial 2024-25',
        'type': 'Commercial',
        'effectiveFrom': Timestamp.fromDate(DateTime(2024, 4, 1)),
        'effectiveTo': Timestamp.fromDate(DateTime(2025, 3, 31)),
        'fixedCharge': 200.0,
        'electricityDutyPercent': 12.0,
        'slabs': [
          {'min': 0, 'max': 50, 'rate': 5.00},
          {'min': 51, 'max': 100, 'rate': 7.00},
          {'min': 101, 'max': 200, 'rate': 9.00},
          {'min': 201, 'max': 999999, 'rate': 11.00},
        ],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      }
    ];
    
    final batch = _firestore.batch();
    
    for (final profile in tariffProfiles) {
      final docRef = _firestore.collection('tariff_profiles').doc(profile['profileId'] as String);
      batch.set(docRef, profile);
    }
    
    await batch.commit();
    print('Created ${tariffProfiles.length} tariff profiles');
  }
  
  /// Create sample recharge packs
  static Future<void> _createRechargePacks() async {
    print('Creating recharge packs...');
    
    final rechargePacks = [
      {
        'name': 'Small Pack',
        'units': 50.0,
        'pricePerUnit': 4.0,
        'totalPrice': 200.0,
        'discount': 0.0,
        'isActive': true,
        'displayOrder': 1,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Medium Pack',
        'units': 100.0,
        'pricePerUnit': 3.8,
        'totalPrice': 380.0,
        'discount': 5.0,
        'isActive': true,
        'displayOrder': 2,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Large Pack',
        'units': 200.0,
        'pricePerUnit': 3.5,
        'totalPrice': 700.0,
        'discount': 10.0,
        'isActive': true,
        'displayOrder': 3,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Extra Large Pack',
        'units': 500.0,
        'pricePerUnit': 3.2,
        'totalPrice': 1600.0,
        'discount': 15.0,
        'isActive': true,
        'displayOrder': 4,
        'createdAt': FieldValue.serverTimestamp(),
      }
    ];
    
    final batch = _firestore.batch();
    
    for (final pack in rechargePacks) {
      final docRef = _firestore.collection('recharge_packs').doc();
      batch.set(docRef, pack);
    }
    
    await batch.commit();
    print('Created ${rechargePacks.length} recharge packs');
  }
  
  /// Create a sample user for testing
  static Future<void> createSampleUser(String uid, String email, String name) async {
    print('Creating sample user...');
    
    final userData = {
      'uid': uid,
      'email': email,
      'name': name,
      'role': 'user',
      'phoneNumber': '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    
    await _firestore.collection('users').doc(uid).set(userData);
    print('Created sample user: $name');
  }
  
  /// Create a sample household for testing
  static Future<void> createSampleHousehold({
    required String userId,
    required String flatNumber,
    required String meterNumber,
    required String caNumber,
  }) async {
    print('Creating sample household...');
    
    final householdData = {
      'userId': userId,
      'flatNumber': flatNumber,
      'meterNumber': meterNumber,
      'caNumber': caNumber,
      'connectedLoadKW': 2.0,
      'tariffType': 'Domestic',
      'currentBalance': 500.0,
      'currentBalanceKWh': 100.0,
      'lastReading': 1200.0,
      'lastReadingDate': FieldValue.serverTimestamp(),
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    
    await _firestore.collection('households').add(householdData);
    print('Created sample household for user: $userId');
  }
}
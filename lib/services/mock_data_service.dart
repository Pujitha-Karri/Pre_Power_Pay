import '../models/user.dart' as model;
import '../models/household.dart';

class MockDataService {
  // Mock user data
  static final List<model.User> mockUsers = [
    model.User(
      uid: 'user_001',
      email: 'test@example.com',
      name: 'John Doe',
      role: 'user',
      phoneNumber: '9876543210',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    model.User(
      uid: 'user_002',
      email: 'jane@example.com',
      name: 'Jane Smith',
      role: 'user',
      phoneNumber: '8765432109',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    model.User(
      uid: 'user_003',
      email: 'default@prepowerpay.com',
      name: 'Default User',
      role: 'user',
      phoneNumber: '1234567890',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  // Mock household data
  static final List<Household> mockHouseholds = [
    Household(
      id: 'household_001',
      userId: 'user_001',
      buildingId: 'building_001',
      flatNumber: 'A-101',
      meterNumber: 'MTR-123456',
      caNumber: 'CA-789012',
      connectedLoadKW: 5.5,
      tariffType: 'Domestic',
      currentBalance: 1500.0,
      currentBalanceKWh: 75.0,
      lastReading: 1200.0,
      isActive: true,
      createdAt: DateTime.now().subtract(Duration(days: 30)),
      updatedAt: DateTime.now(),
    ),
    Household(
      id: 'household_002',
      userId: 'user_002',
      buildingId: 'building_002',
      flatNumber: 'B-202',
      meterNumber: 'MTR-789012',
      caNumber: 'CA-345678',
      connectedLoadKW: 3.2,
      tariffType: 'Commercial',
      currentBalance: 2500.0,
      currentBalanceKWh: 125.0,
      lastReading: 2000.0,
      isActive: true,
      createdAt: DateTime.now().subtract(Duration(days: 45)),
      updatedAt: DateTime.now(),
    ),
    Household(
      id: 'household_003',
      userId: 'user_003',
      buildingId: 'building_003',
      flatNumber: 'C-303',
      meterNumber: 'MTR-345678',
      caNumber: 'CA-567890',
      connectedLoadKW: 4.0,
      tariffType: 'Domestic',
      currentBalance: 2000.0,
      currentBalanceKWh: 100.0,
      lastReading: 1500.0,
      isActive: true,
      createdAt: DateTime.now().subtract(Duration(days: 15)),
      updatedAt: DateTime.now(),
    ),
  ];

  // Mock transaction data
  static final List<Map<String, dynamic>> mockTransactions = [
    {
      'id': 'txn_001',
      'householdId': 'household_001',
      'userId': 'user_001',
      'type': 'recharge',
      'amount': 1000.0,
      'units': 50.0,
      'paymentMethod': 'UPI',
      'paymentId': 'upi_12345',
      'status': 'success',
      'balanceBefore': 500.0,
      'balanceAfter': 1500.0,
      'description': 'Recharged 50 kWh',
      'timestamp': DateTime.now().subtract(Duration(days: 5)),
    },
    {
      'id': 'txn_002',
      'householdId': 'household_001',
      'userId': 'user_001',
      'type': 'deduction',
      'amount': -200.0,
      'units': -10.0,
      'paymentMethod': 'Electricity Bill',
      'paymentId': 'bill_67890',
      'status': 'success',
      'balanceBefore': 1700.0,
      'balanceAfter': 1500.0,
      'description': 'Monthly electricity bill',
      'timestamp': DateTime.now().subtract(Duration(days: 2)),
    },
    {
      'id': 'txn_003',
      'householdId': 'household_003',
      'userId': 'user_003',
      'type': 'recharge',
      'amount': 2000.0,
      'units': 100.0,
      'paymentMethod': 'Credit Card',
      'paymentId': 'cc_12345',
      'status': 'success',
      'balanceBefore': 0.0,
      'balanceAfter': 2000.0,
      'description': 'Initial account setup',
      'timestamp': DateTime.now().subtract(Duration(days: 10)),
    },
    {
      'id': 'txn_004',
      'householdId': 'household_003',
      'userId': 'user_003',
      'type': 'deduction',
      'amount': -500.0,
      'units': -25.0,
      'paymentMethod': 'Electricity Bill',
      'paymentId': 'bill_12345',
      'status': 'success',
      'balanceBefore': 2000.0,
      'balanceAfter': 1500.0,
      'description': 'Monthly electricity bill',
      'timestamp': DateTime.now().subtract(Duration(days: 3)),
    },
  ];

  // Mock monthly readings data
  static final List<Map<String, dynamic>> mockMonthlyReadings = [
    {
      'id': 'reading_001',
      'householdId': 'household_001',
      'userId': 'user_001',
      'month': '2024-01',
      'year': 2024,
      'openingReading': 1000.0,
      'closingReading': 1100.0,
      'unitsConsumed': 100.0,
      'energyCharge': 800.0,
      'fixedCharge': 50.0,
      'electricityDuty': 40.0,
      'totalBill': 890.0,
      'tariffProfileId': 'bescom_domestic_2024',
      'slabBreakdown': {
        'slab1': {'units': 50, 'rate': 3.75, 'amount': 187.50},
        'slab2': {'units': 50, 'rate': 5.20, 'amount': 260.00},
      },
      'readingDate': DateTime(2024, 1, 31),
      'createdAt': DateTime(2024, 1, 31),
    },
    {
      'id': 'reading_002',
      'householdId': 'household_001',
      'userId': 'user_001',
      'month': '2024-02',
      'year': 2024,
      'openingReading': 1100.0,
      'closingReading': 1200.0,
      'unitsConsumed': 100.0,
      'energyCharge': 800.0,
      'fixedCharge': 50.0,
      'electricityDuty': 40.0,
      'totalBill': 890.0,
      'tariffProfileId': 'bescom_domestic_2024',
      'slabBreakdown': {
        'slab1': {'units': 50, 'rate': 3.75, 'amount': 187.50},
        'slab2': {'units': 50, 'rate': 5.20, 'amount': 260.00},
      },
      'readingDate': DateTime(2024, 2, 29),
      'createdAt': DateTime(2024, 2, 29),
    },
  ];

  // Mock recharge packs
  static final List<Map<String, dynamic>> mockRechargePacks = [
    {
      'id': 'pack_001',
      'name': '20 Units',
      'units': 20,
      'pricePerUnit': 20.0,
      'totalPrice': 400.0,
      'discount': 0,
      'isActive': true,
      'displayOrder': 1,
    },
    {
      'id': 'pack_002',
      'name': '40 Units',
      'units': 40,
      'pricePerUnit': 20.0,
      'totalPrice': 800.0,
      'discount': 0,
      'isActive': true,
      'displayOrder': 2,
    },
    {
      'id': 'pack_003',
      'name': '80 Units',
      'units': 80,
      'pricePerUnit': 20.0,
      'totalPrice': 1600.0,
      'discount': 5,
      'isActive': true,
      'displayOrder': 3,
    },
    {
      'id': 'pack_004',
      'name': '100 Units',
      'units': 100,
      'pricePerUnit': 20.0,
      'totalPrice': 2000.0,
      'discount': 10,
      'isActive': true,
      'displayOrder': 4,
    },
  ];

  // Mock tariff profiles
  static final List<Map<String, dynamic>> mockTariffProfiles = [
    {
      'id': 'bescom_domestic_2024',
      'name': 'BESCOM Domestic 2024-25',
      'type': 'Domestic',
      'effectiveFrom': DateTime(2024, 4, 1),
      'effectiveTo': DateTime(2025, 3, 31),
      'fixedCharge': 50.0,
      'electricityDutyPercent': 5.0,
      'slabs': [
        {'min': 0, 'max': 50, 'rate': 3.75},
        {'min': 51, 'max': 100, 'rate': 5.20},
        {'min': 101, 'max': 200, 'rate': 7.20},
        {'min': 201, 'max': 999999, 'rate': 8.50},
      ],
      'isActive': true,
      'createdAt': DateTime(2024, 3, 1),
    },
    {
      'id': 'bescom_commercial_2024',
      'name': 'BESCOM Commercial 2024-25',
      'type': 'Commercial',
      'effectiveFrom': DateTime(2024, 4, 1),
      'effectiveTo': DateTime(2025, 3, 31),
      'fixedCharge': 100.0,
      'electricityDutyPercent': 5.0,
      'slabs': [
        {'min': 0, 'max': 50, 'rate': 5.00},
        {'min': 51, 'max': 100, 'rate': 6.50},
        {'min': 101, 'max': 200, 'rate': 8.00},
        {'min': 201, 'max': 999999, 'rate': 9.50},
      ],
      'isActive': true,
      'createdAt': DateTime(2024, 3, 1),
    },
  ];

  // Mock notifications
  static final List<Map<String, dynamic>> mockNotifications = [
    {
      'id': 'notif_001',
      'userId': 'user_001',
      'title': 'Low Balance Alert',
      'message': 'Your balance is below ₹1000. Please recharge soon.',
      'type': 'low_balance',
      'isRead': false,
      'data': {},
      'createdAt': DateTime.now().subtract(Duration(days: 1)),
    },
    {
      'id': 'notif_002',
      'userId': 'user_001',
      'title': 'Recharge Successful',
      'message': 'Your account has been successfully recharged with 50 kWh.',
      'type': 'recharge_success',
      'isRead': true,
      'data': {},
      'createdAt': DateTime.now().subtract(Duration(days: 5)),
    },
    {
      'id': 'notif_003',
      'userId': 'user_003',
      'title': 'Welcome to Prepaid Power Pay',
      'message': 'Your account has been successfully created. Your initial balance is ₹2000.',
      'type': 'welcome',
      'isRead': false,
      'data': {},
      'createdAt': DateTime.now().subtract(Duration(days: 9)),
    },
    {
      'id': 'notif_004',
      'userId': 'user_003',
      'title': 'Low Balance Alert',
      'message': 'Your balance is below ₹1500. Please recharge soon.',
      'type': 'low_balance',
      'isRead': false,
      'data': {},
      'createdAt': DateTime.now().subtract(Duration(days: 2)),
    },
  ];

  // Get user by email and password
  static model.User? getUserByEmailAndPassword(String email, String password) {
    // For demo purposes, we'll accept any password for the test users
    try {
      return mockUsers.firstWhere((user) => user.email == email);
    } catch (e) {
      // If firstWhere throws StateError, it means user doesn't exist
      return null;
    }
  }

  // Get household by user ID
  static Household? getHouseholdByUserId(String userId) {
    try {
      return mockHouseholds.firstWhere((household) => household.userId == userId);
    } catch (e) {
      return null;
    }
  }

  // Get transactions by household ID
  static List<Map<String, dynamic>> getTransactionsByHouseholdId(String householdId) {
    return mockTransactions
        .where((transaction) => transaction['householdId'] == householdId)
        .toList();
  }

  // Get monthly readings by household ID
  static List<Map<String, dynamic>> getMonthlyReadingsByHouseholdId(String householdId) {
    return mockMonthlyReadings
        .where((reading) => reading['householdId'] == householdId)
        .toList();
  }

  // Get recharge packs
  static List<Map<String, dynamic>> getRechargePacks() {
    return mockRechargePacks
        .where((pack) => pack['isActive'] == true)
        .toList();
  }

  // Get tariff profile by ID
  static Map<String, dynamic>? getTariffProfileById(String id) {
    try {
      return mockTariffProfiles.firstWhere((profile) => profile['id'] == id);
    } catch (e) {
      return null;
    }
  }

  // Get notifications by user ID
  static List<Map<String, dynamic>> getNotificationsByUserId(String userId) {
    return mockNotifications
        .where((notification) => notification['userId'] == userId)
        .toList();
  }

  // Process recharge
  static Map<String, dynamic> processRecharge({
    required String householdId,
    required String userId,
    required double amount,
    required double units,
    required String paymentMethod,
  }) {
    // Find the household
    final household = mockHouseholds.firstWhere(
      (h) => h.id == householdId,
      orElse: () => mockHouseholds[0],
    );

    // Update household balance
    final index = mockHouseholds.indexOf(household);
    if (index != -1) {
      mockHouseholds[index] = Household(
        id: household.id,
        userId: household.userId,
        buildingId: household.buildingId,
        flatNumber: household.flatNumber,
        meterNumber: household.meterNumber,
        caNumber: household.caNumber,
        connectedLoadKW: household.connectedLoadKW,
        tariffType: household.tariffType,
        currentBalance: household.currentBalance + amount,
        currentBalanceKWh: household.currentBalanceKWh + units,
        lastReading: household.lastReading,
        isActive: household.isActive,
        createdAt: household.createdAt,
        updatedAt: DateTime.now(),
      );
    }

    // Create transaction record
    final transaction = {
      'id': 'txn_${DateTime.now().millisecondsSinceEpoch}',
      'householdId': householdId,
      'userId': userId,
      'type': 'recharge',
      'amount': amount,
      'units': units,
      'paymentMethod': paymentMethod,
      'paymentId': 'payment_${DateTime.now().millisecondsSinceEpoch}',
      'status': 'success',
      'balanceBefore': household.currentBalance,
      'balanceAfter': household.currentBalance + amount,
      'description': 'Recharged $units kWh',
      'timestamp': DateTime.now(),
    };

    // Add to mock transactions
    mockTransactions.add(transaction);

    return transaction;
  }
}
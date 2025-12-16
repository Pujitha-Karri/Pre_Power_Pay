# P3 Prepaid Power Pay - Documentation

This document provides detailed information about the implementation of the P3 Prepaid Power Pay Flutter application, including key code snippets showing the implementation of core features.

## Table of Contents
1. [Splash Screen Implementation](#splash-screen-implementation)
2. [UI Theme Configuration](#ui-theme-configuration)
3. [Authentication Flows](#authentication-flows)
4. [BESCOM Billing Calculation](#bescom-billing-calculation)
5. [PDF Generation Features](#pdf-generation-features)
6. [Navigation System](#navigation-system)
7. [Configuration Files](#configuration-files)
8. [Directory Structure](#directory-structure)

## Splash Screen Implementation

The splash screen features a fade-in animation with precise timing controls:

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  final Function(String)? onNavigate;

  SplashScreen({this.onNavigate});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    
    // Create animation controller for fade-in effect
    _controller = AnimationController(
      duration: Duration(milliseconds: 700), // 700ms fade-in as specified
      vsync: this,
    );
    
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_controller);
    
    // Start the fade-in animation
    _controller.forward();
    
    // After fade-in and hold, navigate to appropriate screen
    // Total time: 700ms fade-in + 1300ms hold = 2000ms as specified
    Future.delayed(Duration(milliseconds: 2000), () async {
      if (widget.onNavigate != null) {
        // Use the callback if provided
        SharedPreferences prefs = await SharedPreferences.getInstance();
        bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        
        if (isLoggedIn) {
          widget.onNavigate!('home');
        } else {
          widget.onNavigate!('login');
        }
      } else {
        // Fallback to default navigation
        SharedPreferences prefs = await SharedPreferences.getInstance();
        bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        
        if (isLoggedIn) {
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0C3B5A), // Deep classic blue background
      body: Center(
        child: FadeTransition(
          opacity: _opacityAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // P3 Logo - using the correct asset
              Image.asset(
                'assets/images/p3_logo.jpg',
                height: 120,
                width: 120,
              ),
              SizedBox(height: 20),
              Text(
                'P3 - Pre Power Pay',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 30),
              // Add a subtle loading indicator
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## UI Theme Configuration

The application uses a classic UI theme with the specified color palette:

```dart
import 'package:flutter/material.dart';

class AppTheme {
  // Classic UI theme as specified in the guide
  static const Color primary = Color(0xFF0C3B5A); // Deep blue
  static const Color secondary = Color(0xFF1F7A8C); // Teal
  static const Color background = Color(0xFFF1F3F5); // Light gray background
  
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      background: background,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 2,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: Colors.red),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: primary,
      unselectedItemColor: Colors.grey,
      elevation: 8,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: Colors.black87,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: Colors.black87,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        color: Colors.black54,
      ),
    ),
  );
}
```

## Authentication Flows

The authentication system supports both mock and Firebase authentication:

```dart
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bescom_account.dart';

class MockUser {
  final String id;
  final String email;
  final String name;
  final String password;

  MockUser({
    required this.id,
    required this.email,
    required this.name,
    required this.password,
  });
}

class AuthServiceMock {
  // Predefined test users
  static final List<MockUser> _users = [
    MockUser(
      id: 'user_001',
      email: 'test@example.com',
      name: 'John Doe',
      password: 'password123',
    ),
    MockUser(
      id: 'user_002',
      email: 'jane@example.com',
      name: 'Jane Smith',
      password: 'password123',
    ),
    MockUser(
      id: 'user_003',
      email: 'default@prepowerpay.com',
      name: 'Default User',
      password: 'Password123',
    ),
  ];

  // Predefined household accounts
  static final Map<String, BescomAccount> _households = {
    'user_001': BescomAccount(
      caNumber: 'CA-789012',
      meterNumber: 'MTR-123456',
      flatNumber: 'A-101',
      buildingId: 'BLD-001',
      tariffType: 'Domestic',
      currentBalance: 1500.0,
      currentUnits: 75.0,
      lastReading: 1200.0,
    ),
    'user_002': BescomAccount(
      caNumber: 'CA-345678',
      meterNumber: 'MTR-789012',
      flatNumber: 'B-202',
      buildingId: 'BLD-002',
      tariffType: 'Commercial',
      currentBalance: 2500.0,
      currentUnits: 125.0,
      lastReading: 2000.0,
    ),
    'user_003': BescomAccount(
      caNumber: 'CA-567890',
      meterNumber: 'MTR-345678',
      flatNumber: 'C-303',
      buildingId: 'BLD-003',
      tariffType: 'Domestic',
      currentBalance: 2000.0,
      currentUnits: 100.0,
      lastReading: 1500.0,
    ),
  };

  // Current logged in user
  MockUser? _currentUser;

  // Check if user is authenticated
  bool get isAuthenticated => _currentUser != null;

  // Get current user
  MockUser? get currentUser => _currentUser;

  // Get current user's household
  BescomAccount? get currentHousehold {
    if (_currentUser == null) return null;
    return _households[_currentUser!.id];
  }

  // Sign in with email and password (supports both mock and Firebase)
  Future<MockUser> signInWithEmailAndPassword(String email, String password) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 500));
    
    // Try Firebase authentication first (if configured)
    try {
      // Check if Firebase is initialized
      if (FirebaseAuth.instance != null) {
        final firebaseUser = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        
        // If successful, create or get user from Firestore
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(firebaseUser.user!.uid)
            .get();
        
        if (userDoc.exists) {
          final userData = userDoc.data()!;
          final user = MockUser(
            id: firebaseUser.user!.uid,
            email: userData['email'],
            name: userData['name'],
            password: '', // Firebase handles password
          );
          
          _currentUser = user;
          return user;
        }
      }
    } catch (e) {
      // Firebase auth failed, continue with mock auth
      print('Firebase auth failed: $e');
    }
    
    // Fall back to mock authentication
    final user = _users.firstWhere(
      (u) => u.email == email && u.password == password,
      orElse: () => throw Exception('Invalid email or password'),
    );
    
    _currentUser = user;
    return user;
  }

  // Sign up with email and password (supports both mock and Firebase)
  Future<MockUser> signUpWithEmailAndPassword(
    String email, 
    String password, 
    String name, {
    String? caNumber,
    String? meterNumber,
  }) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 500));
    
    // Try Firebase authentication first (if configured)
    try {
      // Check if Firebase is initialized
      if (FirebaseAuth.instance != null) {
        final firebaseUser = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        
        // Create user document in Firestore
        await FirebaseFirestore.instance
            .collection('users')
            .doc(firebaseUser.user!.uid)
            .set({
          'email': email,
          'name': name,
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        // Create household document
        await FirebaseFirestore.instance
            .collection('households')
            .doc(firebaseUser.user!.uid)
            .set({
          'caNumber': caNumber ?? 'CA-${100000 + DateTime.now().millisecondsSinceEpoch}',
          'meterNumber': meterNumber ?? 'MTR-${100000 + DateTime.now().millisecondsSinceEpoch}',
          'flatNumber': 'FLAT-${DateTime.now().millisecondsSinceEpoch}',
          'buildingId': 'BLD-${DateTime.now().millisecondsSinceEpoch}',
          'tariffType': 'Domestic',
          'currentBalance': 0.0,
          'currentUnits': 0.0,
          'lastReading': 0.0,
          'userId': firebaseUser.user!.uid,
        });
        
        final user = MockUser(
          id: firebaseUser.user!.uid,
          email: email,
          name: name,
          password: '', // Firebase handles password
        );
        
        _currentUser = user;
        return user;
      }
    } catch (e) {
      // Firebase auth failed, continue with mock auth
      print('Firebase auth failed: $e');
    }
    
    // Fall back to mock authentication
    // Check if user already exists
    final existingUser = _users.firstWhere(
      (u) => u.email == email,
      orElse: () => MockUser(id: '', email: '', name: '', password: ''),
    );
    
    if (existingUser.id.isNotEmpty) {
      throw Exception('User with this email already exists');
    }
    
    // Create new user
    final newUser = MockUser(
      id: 'user_${_users.length + 1}',
      email: email,
      name: name,
      password: password,
    );
    
    _users.add(newUser);
    _currentUser = newUser;
    
    // Create household for new user with provided or default values
    _households[newUser.id] = BescomAccount(
      caNumber: caNumber ?? 'CA-${100000 + _users.length}',
      meterNumber: meterNumber ?? 'MTR-${100000 + _users.length}',
      flatNumber: 'FLAT-${_users.length}',
      buildingId: 'BLD-${_users.length}',
      tariffType: 'Domestic',
      currentBalance: 0.0,
      currentUnits: 0.0,
      lastReading: 0.0,
    );
    
    return newUser;
  }

  // Sign out (supports both mock and Firebase)
  Future<void> signOut() async {
    await Future.delayed(Duration(milliseconds: 200));
    
    // Try Firebase sign out first (if configured)
    try {
      if (FirebaseAuth.instance != null) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (e) {
      // Firebase sign out failed, continue with mock sign out
      print('Firebase sign out failed: $e');
    }
    
    _currentUser = null;
  }

  // Update household balance
  void updateHouseholdBalance(double amount, double units) {
    if (_currentUser == null) return;
    
    final household = _households[_currentUser!.id];
    if (household != null) {
      _households[_currentUser!.id] = BescomAccount(
        caNumber: household.caNumber,
        meterNumber: household.meterNumber,
        flatNumber: household.flatNumber,
        buildingId: household.buildingId,
        tariffType: household.tariffType,
        currentBalance: household.currentBalance + amount,
        currentUnits: household.currentUnits + units,
        lastReading: household.lastReading,
      );
    }
  }
}
```

## BESCOM Billing Calculation

The billing system implements accurate slab-wise calculation for all tariff categories:

```dart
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
```

## PDF Generation Features

The application generates professional PDF bills and tariff explanations:

```dart
import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart' as pw_pdf;
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import '../services/billing_service.dart';

class PdfGenerator {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  // Generate a professional electricity bill PDF
  static Future<Uint8List> generateMonthlyBillPdf({
    required BillResult bill,
    required Map<String, dynamic> user,
    required TariffCategory tariff,
    required double previousReading,
    required double currentReading,
  }) async {
    final doc = pw.Document();
    
    // Load logo
    final logoData = await rootBundle.load('assets/images/p3_logo.jpg');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    doc.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              // Header with logo and app name
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Image(logoImage, width: 50, height: 50),
                  pw.Column(
                    children: [
                      pw.Text(
                        'P3 - Pre Power Pay',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Electricity Bill',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              
              // User and billing information
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Bill To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(user['name'] ?? 'N/A'),
                      pw.Text(user['caNumber'] ?? 'N/A'),
                      pw.Text(user['flatNumber'] ?? 'N/A'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Bill Date: ${_dateFormat.format(DateTime.now())}'),
                      pw.Text('Category: ${bill.category}'),
                      pw.Text('Bill No: ${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              
              // Meter readings
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  children: [
                    pw.Text('Meter Readings', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Previous Reading:'),
                        pw.Text(previousReading.toStringAsFixed(2)),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Current Reading:'),
                        pw.Text(currentReading.toStringAsFixed(2)),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Units Consumed:'),
                        pw.Text(bill.units.toStringAsFixed(2)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Slab-wise calculation table
              pw.Text('Energy Charges Breakdown', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Table.fromTextArray(
                context: context,
                data: <List<String>>[
                  <String>['Slab', 'Units', 'Rate (₹)', 'Amount (₹)'],
                  ...bill.slabBreakdown.map((s) => [
                    '${s.from}-${s.to}',
                    '${s.units.toStringAsFixed(2)}',
                    '${s.rate.toStringAsFixed(2)}',
                    '${s.amount.toStringAsFixed(2)}'
                  ]),
                ],
              ),
              pw.SizedBox(height: 20),
              
              // Charges summary
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Energy Charges:'),
                        pw.Text('₹${bill.energyCharges.toStringAsFixed(2)}'),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Fixed Charges:'),
                        pw.Text('₹${bill.fixedCharges.toStringAsFixed(2)}'),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Meter Rent:'),
                        pw.Text('₹${bill.meterRent.toStringAsFixed(2)}'),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Electricity Duty (${tariff.electricityDutyPercent}%):'),
                        pw.Text('₹${bill.electricityDuty.toStringAsFixed(2)}'),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('FAC/PAC (${tariff.facPercent}%):'),
                        pw.Text('₹${bill.fppac.toStringAsFixed(2)}'),
                      ],
                    ),
                    if (bill.gst > 0) ...[
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('GST (${tariff.gstPercent}%):'),
                          pw.Text('₹${bill.gst.toStringAsFixed(2)}'),
                        ],
                      ),
                    ],
                    pw.Divider(),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Total Payable:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('₹${bill.totalPayable.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Tariff information
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: pw_pdf.PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Tariff Information', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(tariff.name),
                    pw.Text('Effective From: ${tariff.effectiveFrom}'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    
    return doc.save();
  }

  // Generate educational tariff explanation PDF
  static Future<Uint8List> generateTariffExplanationPdf() async {
    final doc = pw.Document();
    
    // Load logo
    final logoData = await rootBundle.load('assets/images/p3_logo.jpg');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    doc.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Image(logoImage, width: 50, height: 50),
                  pw.Column(
                    children: [
                      pw.Text(
                        'P3 - Pre Power Pay',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Know Your Tariff',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              
              // Title
              pw.Text('Understanding Your Electricity Bill', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 15),
              
              // Electricity Duty
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('What is Electricity Duty?', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text('Electricity Duty is a tax levied by the state government on the consumption of electricity. It is typically calculated as a percentage of the total energy charges, fixed charges, and meter rent. In Karnataka, the standard rate is 9% for most categories.'),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              
              // FAC/PAC
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('What is FAC/PAC?', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text('Fuel Adjustment Charge (FAC) or Power Adjustment Charge (PAC) is a mechanism to adjust the cost of fuel used in power generation. This charge is passed on to consumers to reflect the actual cost of fuel, which may vary from the estimated cost used in setting tariff rates.'),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              
              // Slab System
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('How Slab System Works?', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text('BESCOM uses a slab-based tariff system where different rates apply to different consumption brackets. For example, in the domestic category:'),
                    pw.SizedBox(height: 5),
                    pw.Text('• 0-50 units: ₹3.75 per unit'),
                    pw.Text('• 51-100 units: ₹5.20 per unit'),
                    pw.Text('• 101-200 units: ₹7.20 per unit'),
                    pw.Text('• Above 200 units: ₹8.50 per unit'),
                    pw.SizedBox(height: 5),
                    pw.Text('This means if you consume 120 units, you pay:'),
                    pw.Text('• First 50 units: 50 × ₹3.75 = ₹187.50'),
                    pw.Text('• Next 50 units: 50 × ₹5.20 = ₹260.00'),
                    pw.Text('• Remaining 20 units: 20 × ₹7.20 = ₹144.00'),
                    pw.Text('• Total energy charges: ₹591.50'),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              
              // Example Calculation
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Example Calculation', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text('For a domestic consumer with 150 units consumption:'),
                    pw.SizedBox(height: 5),
                    pw.Text('Energy Charges:'),
                    pw.Text('• Slab 1 (0-50 units): 50 × ₹3.75 = ₹187.50'),
                    pw.Text('• Slab 2 (51-100 units): 50 × ₹5.20 = ₹260.00'),
                    pw.Text('• Slab 3 (101-150 units): 50 × ₹7.20 = ₹360.00'),
                    pw.Text('• Total Energy Charges = ₹807.50'),
                    pw.SizedBox(height: 5),
                    pw.Text('Other Charges:'),
                    pw.Text('• Fixed Charges: ₹100.00'),
                    pw.Text('• Meter Rent: ₹20.00'),
                    pw.Text('• Subtotal: ₹927.50'),
                    pw.Text('• Electricity Duty (9%): ₹83.48'),
                    pw.Text('• FAC (5% on energy): ₹40.38'),
                    pw.Text('• Total Payable: ₹1,051.36'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    
    return doc.save();
  }
}
```

## Navigation System

The application implements a comprehensive navigation system between all screens:

```dart
import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/recharge_screen.dart';
import 'screens/history_screen.dart';
import 'screens/bills_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tariff_categories_screen.dart';
import 'services/auth_service_mock.dart';
import 'services/user_manager.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AuthServiceMock _authService = AuthServiceMock();
  bool _isLoggedIn = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      // Use the optimized UserManager to check login status
      bool isLoggedIn = await UserManager.checkLoginStatus();
      
      // Only update state if needed to avoid unnecessary rebuilds
      if (mounted) {
        setState(() {
          _isLoggedIn = isLoggedIn;
          _isLoading = false;
        });
      }
    } catch (e) {
      // If there's an error, assume not logged in and continue
      if (mounted) {
        setState(() {
          _isLoggedIn = false;
          _isLoading = false;
        });
      }
    }
  }

  void _login() {
    if (mounted) {
      setState(() {
        _isLoggedIn = true;
      });
    }
    UserManager.setLoggedIn(true);
  }

  void _logout() {
    _authService.signOut();
    if (mounted) {
      setState(() {
        _isLoggedIn = false;
      });
    }
    UserManager.logout();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text('Loading...'),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'P3 - Pre Power Pay',
      theme: AppTheme.light,
      // Use a Navigator widget to provide navigation context
      home: Builder(
        builder: (BuildContext context) {
          return _isLoggedIn 
            ? HomeScreen(authService: _authService, onLogout: _logout) 
            : SplashScreen(onNavigate: (screen) {
                if (screen == 'login') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LoginScreen(authService: _authService, onLogin: _login),
                    ),
                  );
                } else if (screen == 'home') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomeScreen(authService: _authService, onLogout: _logout),
                    ),
                  );
                }
              });
        },
      ),
      routes: {
        '/splash': (context) => Builder(
          builder: (BuildContext context) {
            return SplashScreen(onNavigate: (screen) {
              if (screen == 'login') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(authService: _authService, onLogin: _login),
                  ),
                );
              } else if (screen == 'home') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomeScreen(authService: _authService, onLogout: _logout),
                  ),
                );
              }
            });
          },
        ),
        '/login': (context) => LoginScreen(authService: _authService, onLogin: _login),
        '/register': (context) => RegisterScreen(authService: _authService, onLogin: _login),
        '/home': (context) => HomeScreen(authService: _authService, onLogout: _logout),
        '/recharge': (context) => RechargeScreen(authService: _authService),
        '/history': (context) => HistoryScreen(authService: _authService),
        '/bills': (context) => BillsScreen(authService: _authService),
        '/analytics': (context) => AnalyticsScreen(authService: _authService),
        '/profile': (context) => ProfileScreen(authService: _authService, onLogout: _logout),
        '/settings': (context) => SettingsScreen(),
        '/tariff': (context) => TariffCategoriesScreen(),
      },
    );
  }
}
```

## Configuration Files

### pubspec.yaml Dependencies

```yaml
name: prepaid_power_pay
description: P3 - Prepaid Power Pay Application
publish_to: none
version: 1.0.0+1

environment:
  sdk: ^3.6.0

dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.5
  cloud_firestore: ^4.8.0
  firebase_core: ^2.15.0
  firebase_auth: ^4.10.0
  shared_preferences: ^2.2.2
  # charts
  fl_chart: ^1.1.1
  # pdf
  pdf: ^3.8.0
  printing: ^5.10.0
  # local notifications
  flutter_local_notifications: ^17.0.0
  # responsive design
  sizer: ^2.0.15
  # additional dependencies
  connectivity_plus: ^6.0.3
  path_provider: ^2.1.3
  intl: ^0.19.0
  cached_network_image: ^3.3.1
  flutter_svg: ^2.0.10
  firebase_messaging: ^14.7.10
  flutter_slidable: ^3.1.0
  open_file: ^3.3.2
  uuid: ^4.4.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/images/logo/
    - assets/tariffs/
    - assets/tariffs/
```

## Directory Structure

The application follows a well-organized directory structure:

```
lib/
├── core/
│   ├── constants/
│   ├── exceptions/
│   └── utils/
├── main.dart
├── main_complete.dart
├── main_simple.dart
├── models/
│   ├── bescom_account.dart
│   ├── bill.dart
│   ├── recharge_pack.dart
│   └── transaction.dart
├── presentation/
│   ├── widgets/
│   └── viewmodels/
├── providers/
│   └── app_provider.dart
├── routes/
│   └── app_routes.dart
├── screens/
│   ├── analytics_screen.dart
│   ├── bill_calculation_screen.dart
│   ├── bills_screen.dart
│   ├── history_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── profile_screen.dart
│   ├── recharge_screen.dart
│   ├── register_screen.dart
│   ├── settings_screen.dart
│   ├── splash_screen.dart
│   └── tariff_categories_screen.dart
├── services/
│   ├── auth_service.dart
│   ├── auth_service_mock.dart
│   ├── billing_service.dart
│   ├── connectivity_service.dart
│   ├── household_service.dart
│   ├── local_storage_service.dart
│   ├── mock_auth_service.dart
│   ├── mock_data_service.dart
│   ├── mock_tariff_service.dart
│   ├── notification_service.dart
│   ├── pdf_service.dart
│   ├── recharge_pack_service.dart
│   ├── recharge_service.dart
│   ├── settings_service.dart
│   ├── tariff_service.dart
│   ├── transaction_service.dart
│   ├── upi_service.dart
│   ├── user_manager.dart
│   └── user_service.dart
├── theme/
│   └── app_theme.dart
├── utils/
│   ├── firestore_initializer.dart
│   └── pdf_generator.dart
└── widgets/
    ├── bottom_nav_bar.dart
    ├── custom_app_bar.dart
    ├── custom_button.dart
    ├── custom_text_field.dart
    ├── dashboard_card.dart
    ├── loading_indicator.dart
    ├── meter_reading_card.dart
    ├── pdf_viewer.dart
    ├── recent_activity_card.dart
    ├── recharge_option_card.dart
    ├── tariff_category_card.dart
    └── transaction_card_widget.dart

assets/
├── images/
│   ├── background/
│   ├── logo/
│   ├── img_app_logo.svg
│   ├── no-image.jpg
│   ├── p3_logo-1762599681403.jpg
│   ├── p3_logo.jpg
│   └── sad_face.svg
└── tariffs/
    ├── bescom_domestic.json
    └── bescom_tariffs.json
```

This documentation provides a comprehensive overview of the P3 Prepaid Power Pay application implementation, showcasing the exact code snippets that make the application function correctly on both emulator and physical devices.
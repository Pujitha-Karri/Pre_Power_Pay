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
# 🚀 P3 (Pre Power Pay) - Complete Implementation Guide

## 📋 Table of Contents
1. [Project Setup](#project-setup)
2. [Firebase Configuration](#firebase-configuration)
3. [Database Structure](#database-structure)
4. [Authentication System](#authentication-system)
5. [Core Features Implementation](#core-features-implementation)
6. [UI/UX Implementation](#ui-ux-implementation)
7. [Testing & Deployment](#testing-deployment)

---

## 1️⃣ Project Setup

### Step 1.1: Create Flutter Project
```bash
flutter create p3_prepaid_power
cd p3_prepaid_power
```

### Step 1.2: Update `pubspec.yaml`
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # Firebase
  firebase_core: ^2.24.2
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
  firebase_storage: ^11.5.6
  
  # State Management
  provider: ^6.1.1
  
  # UI Components
  cupertino_icons: ^1.0.2
  google_fonts: ^6.1.0
  fl_chart: ^0.65.0
  
  # Payment Integration
  razorpay_flutter: ^1.3.6
  upi_india: ^4.0.2
  
  # Notifications
  firebase_messaging: ^14.7.9
  flutter_local_notifications: ^16.3.0
  
  # Image & OCR
  image_picker: ^1.0.5
  google_ml_kit: ^0.16.3
  
  # Utilities
  intl: ^0.18.1
  shared_preferences: ^2.2.2
  uuid: ^4.2.2
  pdf: ^3.10.7
  printing: ^5.11.1
  
  # Network
  http: ^1.1.2
  connectivity_plus: ^5.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
```

### Step 1.3: Run Dependencies
```bash
flutter pub get
```

---

## 2️⃣ Firebase Configuration

### Step 2.1: Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create new project: `P3-Prepaid-Power`
3. Enable Google Analytics (optional)

### Step 2.2: Add Android App
1. Register app with package name: `com.yourcompany.p3_prepaid_power`
2. Download `google-services.json`
3. Place in `android/app/` directory
4. Update `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```
5. Update `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'

android {
    defaultConfig {
        minSdkVersion 21
        multiDexEnabled true
    }
}
```

### Step 2.3: Add iOS App (if needed)
1. Register iOS app with bundle ID
2. Download `GoogleService-Info.plist`
3. Add to `ios/Runner/`

### Step 2.4: Enable Firebase Services
**In Firebase Console:**
- ✅ Authentication → Enable Phone & Email/Password
- ✅ Firestore Database → Create database (Start in test mode)
- ✅ Storage → Enable
- ✅ Cloud Messaging → Enable

---

## 3️⃣ Database Structure

### Step 3.1: Firestore Collections Design

#### Collection: `users`
```javascript
users/{userId}
  ├── uid: String
  ├── phoneNumber: String
  ├── email: String
  ├── name: String
  ├── role: String  // "user" | "admin"
  ├── createdAt: Timestamp
  └── updatedAt: Timestamp
```

#### Collection: `buildings`
```javascript
buildings/{buildingId}
  ├── buildingId: String
  ├── name: String
  ├── address: String
  ├── city: String
  ├── state: String
  ├── pincode: String
  ├── totalHouseholds: Number
  ├── adminId: String
  └── createdAt: Timestamp
```

#### Collection: `households`
```javascript
households/{householdId}
  ├── householdId: String
  ├── userId: String
  ├── buildingId: String
  ├── flatNumber: String
  ├── meterNumber: String
  ├── caNumber: String (BESCOM CA Number)
  ├── connectedLoadKW: Number
  ├── tariffType: String  // "Domestic" | "Commercial"
  ├── currentBalance: Number  // in ₹
  ├── currentBalanceKWh: Number
  ├── lastReadingDate: Timestamp
  ├── lastReading: Number
  ├── isActive: Boolean
  └── createdAt: Timestamp
```

#### Collection: `monthly_readings`
```javascript
monthly_readings/{readingId}
  ├── readingId: String
  ├── householdId: String
  ├── userId: String
  ├── month: String  // "2025-01"
  ├── year: Number
  ├── openingReading: Number
  ├── closingReading: Number
  ├── unitsConsumed: Number
  ├── energyCharge: Number
  ├── fixedCharge: Number
  ├── electricityDuty: Number
  ├── totalBill: Number
  ├── tariffProfileId: String
  ├── slabBreakdown: Map
  │   ├── slab1: { units: 50, rate: 3.75, amount: 187.50 }
  │   ├── slab2: { units: 50, rate: 5.20, amount: 260.00 }
  │   └── ...
  ├── readingDate: Timestamp
  └── createdAt: Timestamp
```

#### Collection: `transactions`
```javascript
transactions/{transactionId}
  ├── transactionId: String
  ├── householdId: String
  ├── userId: String
  ├── type: String  // "recharge" | "deduction"
  ├── amount: Number
  ├── units: Number
  ├── paymentMethod: String  // "UPI" | "Card" | "NetBanking"
  ├── paymentId: String
  ├── status: String  // "pending" | "success" | "failed"
  ├── balanceBefore: Number
  ├── balanceAfter: Number
  ├── description: String
  └── timestamp: Timestamp
```

#### Collection: `recharge_packs`
```javascript
recharge_packs/{packId}
  ├── packId: String
  ├── name: String  // "50 Units"
  ├── units: Number
  ├── pricePerUnit: Number
  ├── totalPrice: Number
  ├── discount: Number
  ├── isActive: Boolean
  └── displayOrder: Number
```

#### Collection: `tariff_profiles`
```javascript
tariff_profiles/{profileId}
  ├── profileId: String
  ├── name: String  // "BESCOM Domestic 2024-25"
  ├── type: String  // "Domestic" | "Commercial"
  ├── effectiveFrom: Timestamp
  ├── effectiveTo: Timestamp
  ├── fixedCharge: Number
  ├── electricityDutyPercent: Number
  ├── slabs: Array
  │   ├── [0]: { min: 0, max: 50, rate: 3.75 }
  │   ├── [1]: { min: 51, max: 100, rate: 5.20 }
  │   ├── [2]: { min: 101, max: 200, rate: 7.20 }
  │   └── [3]: { min: 201, max: 999999, rate: 8.50 }
  ├── isActive: Boolean
  └── createdAt: Timestamp
```

#### Collection: `notifications`
```javascript
notifications/{notificationId}
  ├── notificationId: String
  ├── userId: String
  ├── title: String
  ├── message: String
  ├── type: String  // "low_balance" | "bill_generated" | "recharge_success"
  ├── isRead: Boolean
  ├── data: Map
  └── createdAt: Timestamp
```

### Step 3.2: Create Firestore Indexes
**In Firebase Console → Firestore → Indexes:**
```
Collection: monthly_readings
Fields: householdId (Ascending), month (Descending)

Collection: transactions
Fields: householdId (Ascending), timestamp (Descending)

Collection: notifications
Fields: userId (Ascending), createdAt (Descending)
```

### Step 3.3: Set Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Households - users can only access their own
    match /households/{householdId} {
      allow read, write: if request.auth.uid == resource.data.userId;
    }
    
    // Monthly readings - read only for users
    match /monthly_readings/{readingId} {
      allow read: if request.auth.uid == resource.data.userId;
      allow write: if request.auth.uid == resource.data.userId;
    }
    
    // Transactions - read only
    match /transactions/{transactionId} {
      allow read: if request.auth.uid == resource.data.userId;
      allow create: if request.auth.uid == request.resource.data.userId;
    }
    
    // Recharge packs - public read
    match /recharge_packs/{packId} {
      allow read: if true;
    }
    
    // Tariff profiles - public read
    match /tariff_profiles/{profileId} {
      allow read: if true;
    }
    
    // Notifications
    match /notifications/{notificationId} {
      allow read, update: if request.auth.uid == resource.data.userId;
    }
  }
}
```

---

## 4️⃣ Authentication System

### Step 4.1: Create Auth Service
**File: `lib/services/auth_service.dart`**
```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Phone Authentication
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) codeSent,
    required Function(String error) verificationFailed,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        verificationFailed(e.message ?? 'Verification failed');
      },
      codeSent: (String verificationId, int? resendToken) {
        codeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  // Verify OTP
  Future<UserCredential> verifyOTP({
    required String verificationId,
    required String otp,
  }) async {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: otp,
    );
    return await _auth.signInWithCredential(credential);
  }

  // Email/Password Sign Up
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Create user document
    await _firestore.collection('users').doc(userCredential.user!.uid).set({
      'uid': userCredential.user!.uid,
      'email': email,
      'name': name,
      'role': 'user',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return userCredential;
  }

  // Email/Password Sign In
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Check if user has household
  Future<bool> hasHousehold(String userId) async {
    final households = await _firestore
        .collection('households')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();
    return households.docs.isNotEmpty;
  }
}
```

### Step 4.2: Create Login Screen
**File: `lib/screens/auth/login_screen.dart`**
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Icon(Icons.bolt, size: 80, color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'P3',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Pre Power Pay',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 48),

                  // Login Form
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _emailController,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter email';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: Icon(Icons.lock),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter password';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFF6366F1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: _isLoading
                                    ? CircularProgressIndicator(color: Colors.white)
                                    : Text(
                                        'Login',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/register');
                    },
                    child: Text(
                      'Don\'t have an account? Register',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        await context.read<AuthService>().signInWithEmail(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
        Navigator.pushReplacementNamed(context, '/home');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: ${e.toString()}')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
```

---

## 5️⃣ Core Features Implementation

### Step 5.1: BESCOM Billing Calculator
**File: `lib/services/billing_service.dart`**
```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class BillingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Calculate bill based on BESCOM tariff
  Future<Map<String, dynamic>> calculateBill({
    required double units,
    required String tariffProfileId,
  }) async {
    // Fetch tariff profile
    DocumentSnapshot tariffDoc = await _firestore
        .collection('tariff_profiles')
        .doc(tariffProfileId)
        .get();

    if (!tariffDoc.exists) {
      throw Exception('Tariff profile not found');
    }

    Map<String, dynamic> tariff = tariffDoc.data() as Map<String, dynamic>;
    List<dynamic> slabs = tariff['slabs'];
    double fixedCharge = tariff['fixedCharge'].toDouble();
    double dutyPercent = tariff['electricityDutyPercent'].toDouble();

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
      'tariffProfileId': tariffProfileId,
    };
  }

  // Generate monthly bill
  Future<void> generateMonthlyBill({
    required String householdId,
    required String userId,
    required double currentReading,
  }) async {
    // Get household details
    DocumentSnapshot householdDoc =
        await _firestore.collection('households').doc(householdId).get();

    Map<String, dynamic> household = householdDoc.data() as Map<String, dynamic>;
    double lastReading = household['lastReading'].toDouble();
    double unitsConsumed = currentReading - lastReading;

    // Get tariff profile
    String tariffProfileId = 'bescom_domestic_2024'; // Default

    // Calculate bill
    Map<String, dynamic> billData = await calculateBill(
      units: unitsConsumed,
      tariffProfileId: tariffProfileId,
    );

    // Get current month/year
    DateTime now = DateTime.now();
    String month = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    // Save monthly reading
    await _firestore.collection('monthly_readings').add({
      'householdId': householdId,
      'userId': userId,
      'month': month,
      'year': now.year,
      'openingReading': lastReading,
      'closingReading': currentReading,
      ...billData,
      'readingDate': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Update household
    await _firestore.collection('households').doc(householdId).update({
      'lastReading': currentReading,
      'lastReadingDate': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
```

### Step 5.2: Recharge Service
**File: `lib/services/recharge_service.dart`**
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class RechargeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = Uuid();

  // Get available recharge packs
  Future<List<Map<String, dynamic>>> getRechargePacks() async {
    QuerySnapshot snapshot = await _firestore
        .collection('recharge_packs')
        .where('isActive', isEqualTo: true)
        .orderBy('displayOrder')
        .get();

    return snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
        .toList();
  }

  // Process recharge
  Future<String> processRecharge({
    required String householdId,
    required String userId,
    required double amount,
    required double units,
    required String paymentMethod,
    required String paymentId,
  }) async {
    String transactionId = _uuid.v4();

    // Get current balance
    DocumentSnapshot householdDoc =
        await _firestore.collection('households').doc(householdId).get();
    Map<String, dynamic> household = householdDoc.data() as Map<String, dynamic>;
    
    double balanceBefore = household['currentBalance']?.toDouble() ?? 0;
    double balanceAfter = balanceBefore + amount;

    double kwhBefore = household['currentBalanceKWh']?.toDouble() ?? 0;
    double kwhAfter = kwhBefore + units;

    // Create transaction
    await _firestore.collection('transactions').doc(transactionId).set({
      'transactionId': transactionId,
      'householdId': householdId,
      'userId': userId,
      'type': 'recharge',
      'amount': amount,
      'units': units,
      'paymentMethod': paymentMethod,
      'paymentId': paymentId,
      'status': 'success',
      'balanceBefore': balanceBefore,
      'balanceAfter': balanceAfter,
      'description': 'Recharged $units kWh',
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Update household balance
    await _firestore.collection('households').doc(householdId).update({
      'currentBalance': balanceAfter,
      'currentBalanceKWh': kwhAfter,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Send notification
    await _sendNotification(
      userId: userId,
      title: 'Recharge Successful',
      message: 'Your account has been recharged with $units kWh',
      type: 'recharge_success',
    );

    return transactionId;
  }

  Future<void> _sendNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
  }) async {
    await _firestore.collection('notifications').add({
      'notificationId': _uuid.v4(),
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'isRead': false,
      'data': {},
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
```

---

## 6️⃣ UI/UX Implementation

### Step 6.1: Home Screen with Balance Display
**File: `lib/screens/home/home_screen.dart`**
```dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  String? _householdId;

  @override
  void initState() {
    super.initState();
    _loadHousehold();
  }

  Future<void> _loadHousehold() async {
    String userId = _auth.currentUser!.uid;
    QuerySnapshot households = await _firestore
        .collection('households')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();

    if (households.docs.isNotEmpty) {
      setState(() {
        _householdId = households.docs.first.id;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_householdId == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('P3 - Dashboard'),
        backgroundColor: Color(0xFF6366F1),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
          ),
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('households').doc(_householdId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          Map<String, dynamic> household =
              snapshot.data!.data() as Map<String, dynamic>;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildBalanceCard(household),
                  SizedBox(height: 16),
                  _buildQuickActions(),
                  SizedBox(height: 16),
                  _buildUsageChart(),
                  SizedBox(height: 16),
                  _buildRecentTransactions(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBalanceCard(Map<String, dynamic> household) {
    double balanceRupees = household['currentBalance']?.toDouble() ?? 0;
    double balanceKwh = household['currentBalanceKWh']?.toDouble() ?? 0;

    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF6366F1).withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Balance',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              Icon(Icons.bolt, color: Colors.white, size: 28),
            ],
          ),
          SizedBox(height: 16),
          Text(
            '₹${balanceRupees.toStringAsFixed(2)}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${balanceKwh.toStringAsFixed(2)} kWh remaining',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Meter No',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Text(
                      household['meterNumber'] ?? 'N/A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Flat',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Text(
                      household['flatNumber'] ?? 'N/A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildActionCard(
              icon: Icons.add_circle,
              label: 'Recharge',
              color: Color(0xFF10B981),
              onTap: () => Navigator.pushNamed(context, '/recharge'),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              icon: Icons.history,
              label: 'History',
              color: Color(0xFF3B82F6),
              onTap: () => Navigator.pushNamed(context, '/history'),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              icon: Icons.receipt_long,
              label: 'Bills',
              color: Color(0xFFF59E0B),
              onTap: () => Navigator.pushNamed(context, '/bills'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageChart() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Monthly Usage',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/analytics'),
                child: Text('View All'),
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            height: 200,
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('monthly_readings')
                  .where('householdId', isEqualTo: _householdId)
                  .orderBy('month', descending: true)
                  .limit(6)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                List<Map<String, dynamic>> data = snapshot.data!.docs
                    .map((doc) => doc.data() as Map<String, dynamic>)
                    .toList()
                    .reversed
                    .toList();

                if (data.isEmpty) {
                  return Center(
                    child: Text('No usage data available'),
                  );
                }

                return LineChart(
                  LineChartData(
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 && value.toInt() < data.length) {
                              String month = data[value.toInt()]['month'];
                              return Text(
                                month.split('-')[1],
                                style: TextStyle(fontSize: 10),
                              );
                            }
                            return Text('');
                          },
                        ),
                      ),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: data
                            .asMap()
                            .entries
                            .map((e) => FlSpot(
                                  e.key.toDouble(),
                                  e.value['unitsConsumed'].toDouble(),
                                ))
                            .toList(),
                        isCurved: true,
                        color: Color(0xFF6366F1),
                        barWidth: 3,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Color(0xFF6366F1).withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Transactions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/history'),
                child: Text('View All'),
              ),
            ],
          ),
          SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('transactions')
                .where('householdId', isEqualTo: _householdId)
                .orderBy('timestamp', descending: true)
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No transactions yet'),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  Map<String, dynamic> transaction =
                      snapshot.data!.docs[index].data() as Map<String, dynamic>;
                  
                  return _buildTransactionTile(transaction);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(Map<String, dynamic> transaction) {
    bool isRecharge = transaction['type'] == 'recharge';
    DateTime timestamp = (transaction['timestamp'] as Timestamp).toDate();

    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 8),
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isRecharge
              ? Color(0xFF10B981).withOpacity(0.1)
              : Color(0xFFEF4444).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isRecharge ? Icons.add : Icons.remove,
          color: isRecharge ? Color(0xFF10B981) : Color(0xFFEF4444),
        ),
      ),
      title: Text(
        transaction['description'],
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        DateFormat('dd MMM yyyy, hh:mm a').format(timestamp),
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
      trailing: Text(
        '${isRecharge ? '+' : '-'}₹${transaction['amount'].toStringAsFixed(2)}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: isRecharge ? Color(0xFF10B981) : Color(0xFFEF4444),
        ),
      ),
    );
  }
}
```

### Step 6.2: Recharge Screen
**File: `lib/screens/recharge/recharge_screen.dart`**
```dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../services/recharge_service.dart';

class RechargeScreen extends StatefulWidget {
  @override
  _RechargeScreenState createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  final RechargeService _rechargeService = RechargeService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late Razorpay _razorpay;
  
  String? _householdId;
  List<Map<String, dynamic>> _packs = [];
  Map<String, dynamic>? _selectedPack;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    // Load household
    String userId = _auth.currentUser!.uid;
    QuerySnapshot households = await _firestore
        .collection('households')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();

    if (households.docs.isNotEmpty) {
      _householdId = households.docs.first.id;
    }

    // Load recharge packs
    _packs = await _rechargeService.getRechargePacks();
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Recharge'),
        backgroundColor: Color(0xFF6366F1),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Recharge Pack',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: _packs.length,
                    itemBuilder: (context, index) {
                      return _buildPackCard(_packs[index]);
                    },
                  ),
                  SizedBox(height: 24),
                  if (_selectedPack != null) _buildCheckoutSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildPackCard(Map<String, dynamic> pack) {
    bool isSelected = _selectedPack?['id'] == pack['id'];

    return InkWell(
      onTap: () {
        setState(() {
          _selectedPack = pack;
        });
      },
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey[300]!,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? Color(0xFF6366F1).withOpacity(0.3)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bolt,
              size: 40,
              color: isSelected ? Colors.white : Color(0xFF6366F1),
            ),
            SizedBox(height: 12),
            Text(
              '${pack['units'].toInt()} kWh',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey[800],
              ),
            ),
            SizedBox(height: 8),
            Text(
              '₹${pack['totalPrice'].toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Color(0xFF10B981),
              ),
            ),
            if (pack['discount'] > 0)
              Container(
                margin: EdgeInsets.only(top: 8),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${pack['discount']}% OFF',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Color(0xFFF59E0B),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckoutSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          _buildSummaryRow('Units', '${_selectedPack!['units']} kWh'),
          _buildSummaryRow(
            'Price per unit',
            '₹${_selectedPack!['pricePerUnit'].toStringAsFixed(2)}',
          ),
          if (_selectedPack!['discount'] > 0)
            _buildSummaryRow(
              'Discount',
              '${_selectedPack!['discount']}%',
              color: Color(0xFF10B981),
            ),
          Divider(height: 24),
          _buildSummaryRow(
            'Total Amount',
            '₹${_selectedPack!['totalPrice'].toStringAsFixed(2)}',
            isTotal: true,
          ),
          SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _initiatePayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF6366F1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Proceed to Pay',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isTotal = false, Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: color ?? Colors.grey[700],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 20 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: color ?? (isTotal ? Color(0xFF6366F1) : Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  void _initiatePayment() {
    var options = {
      'key': 'YOUR_RAZORPAY_KEY',
      'amount': (_selectedPack!['totalPrice'] * 100).toInt(),
      'name': 'P3 - Pre Power Pay',
      'description': '${_selectedPack!['units']} kWh Recharge',
      'prefill': {
        'contact': _auth.currentUser!.phoneNumber ?? '',
        'email': _auth.currentUser!.email ?? '',
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
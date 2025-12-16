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
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await _auth.signInWithCredential(credential);
          } catch (e) {
            verificationFailed('Failed to complete verification: ${e.toString()}');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          verificationFailed(e.message ?? 'Verification failed: ${e.toString()}');
        },
        codeSent: (String verificationId, int? resendToken) {
          codeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      verificationFailed('Unexpected error during verification: ${e.toString()}');
    }
  }

  // Verify OTP
  Future<UserCredential> verifyOTP({
    required String verificationId,
    required String otp,
  }) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw Exception('OTP verification failed: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error during OTP verification: ${e.toString()}');
    }
  }

  // Email/Password Sign Up
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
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
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw Exception('This email is already registered. Please use a different email or login instead.');
      } else if (e.code == 'invalid-email') {
        throw Exception('The email address is invalid. Please check and try again.');
      } else if (e.code == 'weak-password') {
        throw Exception('The password is too weak. Please use a stronger password.');
      } else {
        throw Exception('Registration failed: ${e.message}');
      }
    } on FirebaseException catch (e) {
      // Handle Firebase-specific errors
      if (e.code == 'unavailable') {
        throw Exception('Firebase services are currently unavailable. Please check your internet connection and try again.');
      } else if (e.code == 'network-request-failed') {
        throw Exception('Network request failed. Please check your internet connection and try again.');
      } else {
        throw Exception('Registration service error: ${e.message}');
      }
    } catch (e) {
      // Handle general exceptions
      if (e.toString().contains('SocketException') || e.toString().contains('Network')) {
        throw Exception('Network error. Please check your internet connection and try again.');
      } else if (e.toString().contains('Timeout')) {
        throw Exception('Request timeout. Please check your internet connection and try again.');
      } else {
        throw Exception('Unexpected error during registration: ${e.toString()}');
      }
    }
  }

  // Email/Password Sign In
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('No user found with this email address.');
      } else if (e.code == 'wrong-password') {
        throw Exception('Incorrect password. Please try again.');
      } else if (e.code == 'invalid-email') {
        throw Exception('The email address is invalid.');
      } else {
        throw Exception('Login failed: ${e.message}');
      }
    } on FirebaseException catch (e) {
      if (e.code == 'network-request-failed') {
        throw Exception('Network request failed. Please check your internet connection and try again.');
      } else {
        throw Exception('Login service error: ${e.message}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Network')) {
        throw Exception('Network error. Please check your internet connection and try again.');
      } else {
        throw Exception('Unexpected error during login: ${e.toString()}');
      }
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: ${e.toString()}');
    }
  }

  // Check if user has household
  Future<bool> hasHousehold() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = 
            await _firestore.collection('users').doc(user.uid).get();
        return userDoc.exists && userDoc.get('householdId') != null;
      }
      return false;
    } catch (e) {
      print('Error checking household: $e');
      return false;
    }
  }
}
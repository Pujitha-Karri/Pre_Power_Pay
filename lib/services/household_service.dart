import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/household.dart';

class HouseholdService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get user's household
  Future<Household?> getUserHousehold() async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser == null) return null;

      QuerySnapshot snapshot = await _firestore
          .collection('households')
          .where('userId', isEqualTo: currentUser.uid)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        DocumentSnapshot doc = snapshot.docs.first;
        return Household.fromJson(doc.data() as Map<String, dynamic>, doc.id);
      }

      return null;
    } on FirebaseException catch (e) {
      throw Exception('Database error while fetching household: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch household: ${e.toString()}');
    }
  }

  // Create or update household
  Future<void> saveHousehold(Household household) async {
    try {
      if (household.id.isEmpty) {
        // Create new household
        await _firestore.collection('households').add(household.toJson());
      } else {
        // Update existing household
        await _firestore.collection('households').doc(household.id).update(household.toJson());
      }
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('You do not have permission to save household data');
      } else {
        throw Exception('Database error while saving household: ${e.message}');
      }
    } catch (e) {
      throw Exception('Failed to save household: ${e.toString()}');
    }
  }

  // Update household balance
  Future<void> updateHouseholdBalance(String householdId, double amount, double units) async {
    try {
      if (householdId.isEmpty) {
        throw Exception('Invalid household ID');
      }
      
      await _firestore.collection('households').doc(householdId).update({
        'currentBalance': FieldValue.increment(amount),
        'currentBalanceKWh': FieldValue.increment(units),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        throw Exception('Household not found');
      } else if (e.code == 'permission-denied') {
        throw Exception('You do not have permission to update household balance');
      } else {
        throw Exception('Database error while updating household balance: ${e.message}');
      }
    } catch (e) {
      throw Exception('Failed to update household balance: ${e.toString()}');
    }
  }

  // Get household by ID
  Future<Household?> getHouseholdById(String householdId) async {
    try {
      if (householdId.isEmpty) {
        throw Exception('Invalid household ID');
      }
      
      DocumentSnapshot doc = await _firestore.collection('households').doc(householdId).get();
      
      if (doc.exists) {
        return Household.fromJson(doc.data() as Map<String, dynamic>, doc.id);
      }
      
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        throw Exception('Household not found');
      } else if (e.code == 'permission-denied') {
        throw Exception('You do not have permission to access this household');
      } else {
        throw Exception('Database error while fetching household: ${e.message}');
      }
    } catch (e) {
      throw Exception('Failed to fetch household: ${e.toString()}');
    }
  }
}
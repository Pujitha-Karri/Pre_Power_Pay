import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class RechargeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = Uuid();

  // Get available recharge packs
  Future<List<Map<String, dynamic>>> getRechargePacks() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('recharge_packs')
          .where('isActive', isEqualTo: true)
          .orderBy('displayOrder')
          .get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      print('Error fetching recharge packs: $e');
      rethrow;
    }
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
    try {
      // Validate inputs
      if (householdId.isEmpty) {
        throw Exception('Invalid household ID');
      }
      if (userId.isEmpty) {
        throw Exception('Invalid user ID');
      }
      if (amount <= 0) {
        throw Exception('Invalid recharge amount');
      }
      if (units <= 0) {
        throw Exception('Invalid units amount');
      }

      String transactionId = _uuid.v4();

      // Get current balance
      DocumentSnapshot householdDoc =
          await _firestore.collection('households').doc(householdId).get();
      
      if (!householdDoc.exists) {
        throw Exception('Household not found');
      }
      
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
    } on FirebaseException catch (e) {
      throw Exception('Database error during recharge: ${e.message}');
    } catch (e) {
      throw Exception('Failed to process recharge: ${e.toString()}');
    }
  }

  Future<void> _sendNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
  }) async {
    try {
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
    } catch (e) {
      // Log error but don't fail the recharge process
      print('Failed to send notification: $e');
    }
  }
}
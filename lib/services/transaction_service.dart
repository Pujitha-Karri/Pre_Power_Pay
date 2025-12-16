import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction.dart' as model;

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get user's transactions
  Future<List<model.Transaction>> getUserTransactions(String householdId, {int limit = 20}) async {
    QuerySnapshot snapshot = await _firestore
        .collection('transactions')
        .where('householdId', isEqualTo: householdId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) {
      return model.Transaction.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }

  // Get transaction by ID
  Future<model.Transaction?> getTransactionById(String transactionId) async {
    DocumentSnapshot doc = await _firestore.collection('transactions').doc(transactionId).get();
    
    if (doc.exists) {
      return model.Transaction.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }
    
    return null;
  }

  // Create transaction
  Future<String> createTransaction(model.Transaction transaction) async {
    DocumentReference docRef = await _firestore.collection('transactions').add(transaction.toJson());
    return docRef.id;
  }

  // Get transactions with pagination
  Future<List<model.Transaction>> getTransactionsPaginated(
    String householdId, 
    DateTime? lastTimestamp, 
    int limit
  ) async {
    Query query = _firestore
        .collection('transactions')
        .where('householdId', isEqualTo: householdId)
        .orderBy('timestamp', descending: true)
        .limit(limit);

    if (lastTimestamp != null) {
      query = query.startAfter([Timestamp.fromDate(lastTimestamp)]);
    }

    QuerySnapshot snapshot = await query.get();

    return snapshot.docs.map((doc) {
      return model.Transaction.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }
}
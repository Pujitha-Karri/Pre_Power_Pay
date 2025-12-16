import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/app_provider.dart';

class RecentTransactionsWidget extends StatelessWidget {
  final VoidCallback onViewAll;

  const RecentTransactionsWidget({Key? key, required this.onViewAll}) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
                onPressed: onViewAll,
                child: Text('View All'),
              ),
            ],
          ),
          SizedBox(height: 12),
          Consumer<AppProvider>(
            builder: (context, appProvider, child) {
              final household = appProvider.currentHousehold;
              
              if (household == null) {
                return Center(
                  child: Text('No household data available'),
                );
              }
              
              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('transactions')
                    .where('householdId', isEqualTo: household.id)
                    .orderBy('timestamp', descending: true)
                    .limit(5)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Error loading transactions'),
                    );
                  }
                  
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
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
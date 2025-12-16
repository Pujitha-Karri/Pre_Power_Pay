import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../core/app_export.dart';
import '../../providers/app_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedPeriod = 'monthly';
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Usage Analytics',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 2.0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Consumer<AppProvider>(
          builder: (context, appProvider, child) {
            final household = appProvider.currentHousehold;
            
            if (household == null) {
              return Center(
                child: Text('No household data available'),
              );
            }
            
            return Column(
              children: [
                // Period selector
                Container(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildPeriodButton('weekly', 'Weekly'),
                      SizedBox(width: 8),
                      _buildPeriodButton('monthly', 'Monthly'),
                      SizedBox(width: 8),
                      _buildPeriodButton('yearly', 'Yearly'),
                    ],
                  ),
                ),
                // Chart
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _getQueryStream(household.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }
                      
                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Error loading analytics data'),
                        );
                      }
                      
                      List<Map<String, dynamic>> data = snapshot.data?.docs
                              .map((doc) => doc.data() as Map<String, dynamic>)
                              .toList() ??
                          [];
                      
                      if (data.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.bar_chart,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No data available',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Your usage data will appear here',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      
                      return _buildChart(data);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
  
  Stream<QuerySnapshot> _getQueryStream(String householdId) {
    switch (_selectedPeriod) {
      case 'weekly':
        return FirebaseFirestore.instance
            .collection('daily_readings')
            .where('householdId', isEqualTo: householdId)
            .orderBy('date', descending: true)
            .limit(7)
            .snapshots();
      case 'monthly':
        return FirebaseFirestore.instance
            .collection('monthly_readings')
            .where('householdId', isEqualTo: householdId)
            .orderBy('month', descending: true)
            .limit(12)
            .snapshots();
      case 'yearly':
        return FirebaseFirestore.instance
            .collection('yearly_readings')
            .where('householdId', isEqualTo: householdId)
            .orderBy('year', descending: true)
            .limit(5)
            .snapshots();
      default:
        return FirebaseFirestore.instance
            .collection('monthly_readings')
            .where('householdId', isEqualTo: householdId)
            .orderBy('month', descending: true)
            .limit(12)
            .snapshots();
    }
  }
  
  Widget _buildPeriodButton(String period, String label) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedPeriod = period;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: _selectedPeriod == period
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outline.withOpacity(0.3),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _selectedPeriod == period ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurface,
          fontSize: 14,
        ),
      ),
    );
  }
  
  Widget _buildChart(List<Map<String, dynamic>> data) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Electricity Usage',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= 0 && value.toInt() < data.length) {
                          if (_selectedPeriod == 'weekly') {
                            DateTime date = (data[value.toInt()]['date'] as Timestamp).toDate();
                            return Text(
                              DateFormat('E').format(date),
                              style: TextStyle(fontSize: 10),
                            );
                          } else if (_selectedPeriod == 'monthly') {
                            String month = data[value.toInt()]['month'];
                            return Text(
                              month.split('-')[1],
                              style: TextStyle(fontSize: 10),
                            );
                          } else {
                            int year = data[value.toInt()]['year'];
                            return Text(
                              year.toString(),
                              style: TextStyle(fontSize: 10),
                            );
                          }
                        }
                        return Text('');
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: true),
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
                    color: Theme.of(context).colorScheme.primary,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
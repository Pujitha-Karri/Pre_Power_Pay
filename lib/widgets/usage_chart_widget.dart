import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../providers/app_provider.dart';
import '../services/mock_data_service.dart';

class UsageChartWidget extends StatelessWidget {
  const UsageChartWidget({Key? key}) : super(key: key);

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
            child: Consumer<AppProvider>(
              builder: (context, appProvider, child) {
                final household = appProvider.currentHousehold;
                
                if (household == null) {
                  return Center(
                    child: Text('No household data available'),
                  );
                }
                
                // Get monthly readings from mock service instead of Firebase
                List<Map<String, dynamic>> data = MockDataService.getMonthlyReadingsByHouseholdId(household.id);
                
                // Sort data by month
                data.sort((a, b) {
                  final aDate = DateTime.parse('${a['year']}-${a['month']}-01');
                  final bDate = DateTime.parse('${b['year']}-${b['month']}-01');
                  return aDate.compareTo(bDate);
                });
                
                // Take only the last 6 months
                if (data.length > 6) {
                  data = data.sublist(data.length - 6);
                }
                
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
}
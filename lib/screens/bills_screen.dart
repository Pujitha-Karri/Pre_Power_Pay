import 'package:flutter/material.dart';
import '../services/auth_service_mock.dart';
import '../services/billing_service.dart';
import '../utils/pdf_generator.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'bill_calculation_screen.dart';

class BillsScreen extends StatefulWidget {
  final AuthServiceMock authService;

  BillsScreen({required this.authService});

  @override
  _BillsScreenState createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  // Mock bill data with detailed information
  final List<Map<String, dynamic>> _bills = [
    {
      'id': 'bill_001',
      'month': 'January 2024',
      'dueDate': '2024-02-10',
      'units': 100.0,
      'status': 'paid',
      'energyCharge': 800.0,
      'fixedCharge': 50.0,
      'electricityDuty': 42.5,
      'totalBill': 892.5,
      'slabBreakdown': [
        {'slabName': '0-50 units', 'units': 50.0, 'rate': 3.75, 'amount': 187.5},
        {'slabName': '51-100 units', 'units': 50.0, 'rate': 5.20, 'amount': 260.0},
      ],
      'tariffProfileName': 'BESCOM Domestic 2024-25',
    },
    {
      'id': 'bill_002',
      'month': 'December 2023',
      'dueDate': '2024-01-10',
      'units': 85.0,
      'status': 'paid',
      'energyCharge': 650.0,
      'fixedCharge': 50.0,
      'electricityDuty': 35.0,
      'totalBill': 735.0,
      'slabBreakdown': [
        {'slabName': '0-50 units', 'units': 50.0, 'rate': 3.75, 'amount': 187.5},
        {'slabName': '51-100 units', 'units': 35.0, 'rate': 5.20, 'amount': 182.0},
      ],
      'tariffProfileName': 'BESCOM Domestic 2024-25',
    },
    {
      'id': 'bill_003',
      'month': 'November 2023',
      'dueDate': '2023-12-10',
      'units': 120.0,
      'status': 'paid',
      'energyCharge': 980.0,
      'fixedCharge': 50.0,
      'electricityDuty': 51.5,
      'totalBill': 1081.5,
      'slabBreakdown': [
        {'slabName': '0-50 units', 'units': 50.0, 'rate': 3.75, 'amount': 187.5},
        {'slabName': '51-100 units', 'units': 50.0, 'rate': 5.20, 'amount': 260.0},
        {'slabName': '101-200 units', 'units': 20.0, 'rate': 7.20, 'amount': 144.0},
      ],
      'tariffProfileName': 'BESCOM Domestic 2024-25',
    },
    {
      'id': 'bill_004',
      'month': 'October 2023',
      'dueDate': '2023-11-10',
      'units': 70.0,
      'status': 'paid',
      'energyCharge': 520.0,
      'fixedCharge': 50.0,
      'electricityDuty': 28.5,
      'totalBill': 598.5,
      'slabBreakdown': [
        {'slabName': '0-50 units', 'units': 50.0, 'rate': 3.75, 'amount': 187.5},
        {'slabName': '51-100 units', 'units': 20.0, 'rate': 5.20, 'amount': 104.0},
      ],
      'tariffProfileName': 'BESCOM Domestic 2024-25',
    },
  ];

  Future<void> _downloadBill(Map<String, dynamic> bill) async {
    try {
      final user = widget.authService.currentUser;
      final household = widget.authService.currentHousehold;
      
      if (user == null || household == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to generate bill: User data not available')),
        );
        return;
      }
      
      // For demo purposes, we'll create a simple bill result
      final billResult = BillResult(
        category: 'Domestic',
        units: bill['units'].toDouble(),
        slabBreakdown: bill['slabBreakdown'].map<SlabBreakdown>((slab) {
          return SlabBreakdown(
            from: 0, // Simplified for demo
            to: 0,   // Simplified for demo
            units: slab['units'].toDouble(),
            rate: slab['rate'].toDouble(),
            amount: slab['amount'].toDouble(),
          );
        }).toList(),
        energyCharges: bill['energyCharge'].toDouble(),
        fixedCharges: bill['fixedCharge'].toDouble(),
        meterRent: 20.0, // Default value
        electricityDuty: bill['electricityDuty'].toDouble(),
        fppac: 0.0, // Default value
        gst: 0.0,   // Default value
        totalPayable: bill['totalBill'].toDouble(),
      );
      
      // Create a simple tariff for demo
      final tariff = TariffCategory(
        id: 'domestic_2024',
        name: bill['tariffProfileName'],
        effectiveFrom: '2024-04-01',
        category: 'Domestic',
        slabs: [
          TariffSlab(upto: 50, rate: 3.75),
          TariffSlab(upto: 100, rate: 5.20),
        ],
        fixedCharge: bill['fixedCharge'].toDouble(),
        electricityDutyPercent: 9.0,
        facPercent: 5.0,
        meterRent: 20.0,
        gstPercent: 0.0,
      );
      
      // Generate PDF
      final pdfData = await PdfGenerator.generateMonthlyBillPdf(
        bill: billResult,
        user: {
          'name': user.name,
          'caNumber': household.caNumber,
          'flatNumber': household.flatNumber,
        },
        tariff: tariff,
        previousReading: 0.0, // Simplified for demo
        currentReading: bill['units'].toDouble(),
      );
      
      // Show PDF preview
      await Printing.layoutPdf(onLayout: (_) => pdfData);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating bill: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Electricity Bills'),
      ),
      body: Column(
        children: [
          // Summary section
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            ),
            child: Column(
              children: [
                Text(
                  'Total Bills',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  '${_bills.length}',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          
          // Calculate new bill button
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BillCalculationScreen(authService: widget.authService),
                    ),
                  );
                },
                icon: Icon(Icons.calculate),
                label: Text('Calculate New Bill'),
              ),
            ),
          ),
          SizedBox(height: 20),
          
          // Bills list
          Expanded(
            child: ListView.builder(
              itemCount: _bills.length,
              itemBuilder: (context, index) {
                final bill = _bills[index];
                final isPaid = bill['status'] == 'paid';
                
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ExpansionTile(
                    title: Text(
                      bill['month'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Due: ${bill['dueDate']}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    trailing: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isPaid 
                            ? Theme.of(context).colorScheme.secondary 
                            : Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isPaid ? 'Paid' : 'Pending',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBillDetail('Units Consumed', '${bill['units'].toStringAsFixed(2)} kWh'),
                            SizedBox(height: 10),
                            _buildBillDetail('Tariff', bill['tariffProfileName']),
                            SizedBox(height: 10),
                            _buildBillDetail('Due Date', bill['dueDate']),
                            SizedBox(height: 15),
                            
                            // Detailed bill breakdown
                            Text(
                              'Bill Breakdown',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 10),
                            
                            // Slab breakdown
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                children: [
                                  // Header
                                  Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            'Slab',
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'Units',
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'Rate',
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'Amount',
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  // Slab details
                                  ...bill['slabBreakdown'].map<Widget>((slab) {
                                    return Container(
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child: Text(slab['slabName']),
                                          ),
                                          Expanded(
                                            child: Text('${slab['units'].toStringAsFixed(1)}'),
                                          ),
                                          Expanded(
                                            child: Text('₹${slab['rate'].toStringAsFixed(2)}'),
                                          ),
                                          Expanded(
                                            child: Text('₹${slab['amount'].toStringAsFixed(2)}'),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  
                                  // Summary
                                  Container(
                                    padding: EdgeInsets.all(12),
                                    child: Column(
                                      children: [
                                        _buildBillSummary('Energy Charges', '₹${bill['energyCharge'].toStringAsFixed(2)}'),
                                        _buildBillSummary('Fixed Charges', '₹${bill['fixedCharge'].toStringAsFixed(2)}'),
                                        _buildBillSummary('Electricity Duty', '₹${bill['electricityDuty'].toStringAsFixed(2)}'),
                                        Divider(),
                                        _buildBillSummary('Total Amount', '₹${bill['totalBill'].toStringAsFixed(2)}', isTotal: true),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            SizedBox(height: 20),
                            // Download button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _downloadBill(bill),
                                icon: Icon(Icons.download),
                                label: Text('Download Bill'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                ),
                              ),
                            ),
                            SizedBox(height: 10),
                            if (!isPaid)
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    // TODO: Implement payment
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Payment functionality would be implemented here')),
                                    );
                                  },
                                  child: Text('Pay Now'),
                                ),
                              ),
                          ],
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

  Widget _buildBillDetail(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
  
  Widget _buildBillSummary(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'dart:typed_data';
import 'dart:convert' show jsonDecode;
import '../services/auth_service_mock.dart';
import '../services/billing_service.dart';
import '../utils/pdf_generator.dart';

class HistoryScreen extends StatefulWidget {
  final AuthServiceMock authService;

  HistoryScreen({required this.authService});

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Mock transaction data
  final List<Map<String, dynamic>> _transactions = [
    {
      'id': 'txn_001',
      'type': 'recharge',
      'amount': 1000.0,
      'units': 50.0,
      'date': '2024-01-15 14:30',
      'status': 'success',
    },
    {
      'id': 'txn_002',
      'type': 'bill',
      'amount': -890.0,
      'units': -44.5,
      'date': '2024-01-10 09:15',
      'status': 'completed',
    },
    {
      'id': 'txn_003',
      'type': 'recharge',
      'amount': 1600.0,
      'units': 80.0,
      'date': '2024-01-05 16:45',
      'status': 'success',
    },
    {
      'id': 'txn_004',
      'type': 'bill',
      'amount': -750.0,
      'units': -37.5,
      'date': '2023-12-10 11:20',
      'status': 'completed',
    },
    {
      'id': 'txn_005',
      'type': 'recharge',
      'amount': 800.0,
      'units': 40.0,
      'date': '2023-12-01 13:10',
      'status': 'success',
    },
  ];

  // Controllers for bill calculation
  final TextEditingController _previousReadingController = TextEditingController();
  final TextEditingController _currentReadingController = TextEditingController();
  BillResult? _billResult;
  TariffCategory? _selectedTariff;
  bool _isCalculating = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _previousReadingController.dispose();
    _currentReadingController.dispose();
    super.dispose();
  }

  // Calculate BESCOM bill based on meter readings
  Future<void> _calculateBill() async {
    setState(() {
      _isCalculating = true;
      _errorMessage = '';
      _billResult = null;
    });

    try {
      final previousReading = double.tryParse(_previousReadingController.text);
      final currentReading = double.tryParse(_currentReadingController.text);

      if (previousReading == null || currentReading == null) {
        throw Exception('Please enter valid meter readings');
      }

      if (currentReading <= previousReading) {
        throw Exception('Current reading must be greater than previous reading');
      }

      final units = currentReading - previousReading;
      
      // Load domestic tariff (default)
      final tariff = await BillingService.getTariffByCategory('domestic');
      if (tariff == null) {
        throw Exception('Unable to load tariff information');
      }

      // Calculate bill using the new function
      final result = BillingService.calculateBillForCategory(tariff, units);

      setState(() {
        _billResult = result;
        _selectedTariff = tariff;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isCalculating = false;
      });
    }
  }

  // View bill PDF
  Future<void> _viewBillPdf() async {
    if (_billResult == null || _selectedTariff == null) return;

    try {
      // Get user info
      final user = widget.authService.currentUser;
      final household = widget.authService.currentHousehold;
      
      final userInfo = {
        'name': user?.name ?? 'N/A',
        'caNumber': household?.caNumber ?? 'N/A',
        'flatNumber': household?.flatNumber ?? 'N/A',
      };

      final previousReading = double.tryParse(_previousReadingController.text) ?? 0.0;
      final currentReading = double.tryParse(_currentReadingController.text) ?? 0.0;

      // Generate PDF
      final pdfBytes = await PdfGenerator.generateMonthlyBillPdf(
        bill: _billResult!,
        user: userInfo,
        tariff: _selectedTariff!,
        previousReading: previousReading,
        currentReading: currentReading,
      );

      // Show PDF preview
      await Printing.layoutPdf(onLayout: (_) => pdfBytes);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate PDF: $e')),
      );
    }
  }

  // View tariff PDF
  Future<void> _viewTariffPdf() async {
    try {
      // Get tariff info
      final tariffInfo = await _loadTariffInfo();

      // For now, show a simple dialog with tariff information
      await showDialog(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: Text('Tariff Information'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Name: ${tariffInfo['name'] ?? 'N/A'}'),
                Text('Effective From: ${tariffInfo['effectiveFrom'] ?? 'N/A'}'),
                Text('Fixed Charge: ₹${tariffInfo['fixedCharge'] ?? '0.00'}'),
                Text('Duty Percent: ${tariffInfo['dutyPercent'] ?? '0'}%'),
                SizedBox(height: 10),
                Text('Slabs:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...(tariffInfo['slabs'] as List<dynamic>?)?.map<Widget>((slab) => 
                  Text('Up to ${slab['upto'] ?? 'above'} units @ ₹${slab['rate']}')
                ).toList() ?? [Text('No slab information available')],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load tariff information: $e')),
      );
    }
  }

  // Load tariff info from JSON
  Future<Map<String, dynamic>> _loadTariffInfo() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/tariffs/bescom_domestic.json');
      return jsonDecode(jsonString);
    } catch (e) {
      // Return default tariff info if loading fails
      return {
        'id': 'bescom_domestic_2024',
        'name': 'BESCOM Domestic 2024-25',
        'effectiveFrom': '2024-04-01',
        'fixedCharge': 100.0,
        'dutyPercent': 9.0,
        'slabs': [
          {'upto': 50, 'rate': 3.75},
          {'upto': 100, 'rate': 5.20},
          {'upto': 200, 'rate': 7.20},
          {'upto': null, 'rate': 8.50},
        ],
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Transaction History'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Bill calculation section
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Calculate Electricity Bill',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Enter your meter readings to calculate your BESCOM bill',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _previousReadingController,
                              decoration: InputDecoration(
                                labelText: 'Previous Reading',
                                border: OutlineInputBorder(),
                                prefixText: 'kWh ',
                              ),
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                          SizedBox(width: 15),
                          Icon(Icons.arrow_forward),
                          SizedBox(width: 15),
                          Expanded(
                            child: TextFormField(
                              controller: _currentReadingController,
                              decoration: InputDecoration(
                                labelText: 'Current Reading',
                                border: OutlineInputBorder(),
                                prefixText: 'kWh ',
                              ),
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                      if (_errorMessage.isNotEmpty)
                        Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _errorMessage,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isCalculating ? null : _calculateBill,
                          child: _isCalculating
                              ? CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                )
                              : Text('Calculate Bill'),
                        ),
                      ),
                      if (_billResult != null) ...[
                        SizedBox(height: 20),
                        Divider(),
                        SizedBox(height: 10),
                        Text(
                          'Bill Breakdown',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        ..._billResult!.slabBreakdown.map((slab) => Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Slab (${slab.from} - ${slab.to}) ${slab.units} kWh @ ₹${slab.rate.toStringAsFixed(2)}'),
                                  Text('₹${slab.amount.toStringAsFixed(2)}'),
                                ],
                              ),
                            )),
                        Divider(),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Energy Charges'),
                              Text('₹${_billResult!.energyCharges.toStringAsFixed(2)}'),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Fixed Charges'),
                              Text('₹${_billResult!.fixedCharges.toStringAsFixed(2)}'),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Meter Rent'),
                              Text('₹${_billResult!.meterRent.toStringAsFixed(2)}'),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Electricity Duty'),
                              Text('₹${_billResult!.electricityDuty.toStringAsFixed(2)}'),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('FAC/PAC'),
                              Text('₹${_billResult!.fppac.toStringAsFixed(2)}'),
                            ],
                          ),
                        ),
                        if (_billResult!.gst > 0)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('GST'),
                                Text('₹${_billResult!.gst.toStringAsFixed(2)}'),
                              ],
                            ),
                          ),
                        Divider(thickness: 2),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Amount',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '₹${_billResult!.totalPayable.toStringAsFixed(2)}',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Bill calculated successfully!',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _viewBillPdf,
                              icon: Icon(Icons.picture_as_pdf),
                              label: Text('View Bill PDF'),
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: _viewTariffPdf,
                              icon: Icon(Icons.info),
                              label: Text('View Tariff'),
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            // Filter section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Filter by',
                        border: OutlineInputBorder(),
                      ),
                      initialValue: 'all',
                      items: [
                        DropdownMenuItem(value: 'all', child: Text('All Transactions')),
                        DropdownMenuItem(value: 'recharge', child: Text('Recharges')),
                        DropdownMenuItem(value: 'bill', child: Text('Bills')),
                      ],
                      onChanged: (value) {
                        // TODO: Implement filtering
                      },
                    ),
                  ),
                  SizedBox(width: 15),
                  IconButton(
                    icon: Icon(Icons.search),
                    onPressed: () {
                      // TODO: Implement search
                    },
                  ),
                ],
              ),
            ),
            // Transaction list
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: _transactions.length,
              itemBuilder: (context, index) {
                final transaction = _transactions[index];
                final isRecharge = transaction['type'] == 'recharge';
                
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isRecharge 
                            ? Theme.of(context).colorScheme.secondary.withOpacity(0.1)
                            : Theme.of(context).colorScheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isRecharge ? Icons.flash_on : Icons.receipt,
                        color: isRecharge 
                            ? Theme.of(context).colorScheme.secondary
                            : Theme.of(context).colorScheme.error,
                      ),
                    ),
                    title: Text(
                      isRecharge ? 'Recharge' : 'Electricity Bill',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 5),
                        Text('${transaction['date']}'),
                        SizedBox(height: 5),
                        Text(
                          transaction['status'],
                          style: TextStyle(
                            color: transaction['status'] == 'success' || transaction['status'] == 'completed'
                                ? Theme.of(context).colorScheme.secondary
                                : Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${isRecharge ? '+' : ''}₹${transaction['amount'].abs().toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isRecharge 
                                ? Theme.of(context).colorScheme.secondary
                                : Theme.of(context).colorScheme.error,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          '${isRecharge ? '+' : ''}${transaction['units'].abs().toStringAsFixed(1)} kWh',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
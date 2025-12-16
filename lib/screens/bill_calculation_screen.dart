import 'package:flutter/material.dart';
import '../services/auth_service_mock.dart';
import '../services/billing_service.dart';
import '../utils/pdf_generator.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';

class BillCalculationScreen extends StatefulWidget {
  final AuthServiceMock authService;

  BillCalculationScreen({required this.authService});

  @override
  _BillCalculationScreenState createState() => _BillCalculationScreenState();
}

class _BillCalculationScreenState extends State<BillCalculationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _previousReadingController = TextEditingController();
  final _currentReadingController = TextEditingController();
  String _selectedCategory = 'domestic';
  BillResult? _billResult;
  TariffCategory? _selectedTariff;
  bool _isLoading = false;
  bool _isCalculating = false;

  // Available categories
  final Map<String, String> _categories = {
    'domestic': 'Domestic (AEH)',
    'commercial': 'Commercial',
    'industrial': 'Industrial (LT Industrial)',
    'construction': 'Construction',
    'educational': 'Schools/Colleges/Temples',
    'hospital': 'Hospitals',
    'ev_charging': 'EV Charging',
    'agriculture': 'Agriculture (IP Sets)',
  };

  @override
  void initState() {
    super.initState();
    _loadDefaultTariff();
  }

  @override
  void dispose() {
    _previousReadingController.dispose();
    _currentReadingController.dispose();
    super.dispose();
  }

  Future<void> _loadDefaultTariff() async {
    try {
      final tariff = await BillingService.getTariffByCategory(_selectedCategory);
      if (mounted) {
        setState(() {
          _selectedTariff = tariff;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading tariff: $e')),
        );
      }
    }
  }

  Future<void> _calculateBill() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isCalculating = true;
    });

    try {
      final previousReading = double.tryParse(_previousReadingController.text.trim()) ?? 0.0;
      final currentReading = double.tryParse(_currentReadingController.text.trim()) ?? 0.0;

      if (currentReading <= previousReading) {
        throw Exception('Current reading must be greater than previous reading');
      }

      // Load the selected tariff
      final tariff = await BillingService.getTariffByCategory(_selectedCategory);
      if (tariff == null) {
        throw Exception('Unable to load tariff information');
      }

      // Calculate units consumed
      final units = BillingService.calculateMonthlyUnits(previousReading, currentReading);

      // Calculate bill
      final bill = BillingService.calculateBillForCategory(tariff, units);

      if (mounted) {
        setState(() {
          _billResult = bill;
          _selectedTariff = tariff;
          _isCalculating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error calculating bill: $e')),
        );
      }
    }
  }

  Future<void> _generateBillPdf() async {
    if (_billResult == null || _selectedTariff == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final user = widget.authService.currentUser;
      final household = widget.authService.currentHousehold;

      final previousReading = double.tryParse(_previousReadingController.text.trim()) ?? 0.0;
      final currentReading = double.tryParse(_currentReadingController.text.trim()) ?? 0.0;

      final pdfData = await PdfGenerator.generateMonthlyBillPdf(
        bill: _billResult!,
        user: {
          'name': user?.name ?? 'N/A',
          'caNumber': household?.caNumber ?? 'N/A',
          'flatNumber': household?.flatNumber ?? 'N/A',
        },
        tariff: _selectedTariff!,
        previousReading: previousReading,
        currentReading: currentReading,
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Show PDF preview
        await Printing.layoutPdf(onLayout: (_) => pdfData);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating PDF: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final household = widget.authService.currentHousehold;

    return Scaffold(
      appBar: AppBar(
        title: Text('Bill Calculation'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account information
              if (household != null) ...[
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account Information',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        SizedBox(height: 10),
                        Text('CA Number: ${household.caNumber}'),
                        Text('Meter Number: ${household.meterNumber}'),
                        Text('Tariff Type: ${household.tariffType}'),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
              ],

              // Meter readings input
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Meter Readings',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      SizedBox(height: 15),
                      TextFormField(
                        controller: _previousReadingController,
                        decoration: InputDecoration(
                          labelText: 'Previous Reading (kWh)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter previous reading';
                          }
                          final reading = double.tryParse(value);
                          if (reading == null || reading < 0) {
                            return 'Please enter a valid reading';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 15),
                      TextFormField(
                        controller: _currentReadingController,
                        decoration: InputDecoration(
                          labelText: 'Current Reading (kWh)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter current reading';
                          }
                          final reading = double.tryParse(value);
                          if (reading == null || reading < 0) {
                            return 'Please enter a valid reading';
                          }
                          // Check if current reading is greater than previous
                          final previousReading = double.tryParse(_previousReadingController.text.trim());
                          if (previousReading != null && reading <= previousReading) {
                            return 'Current reading must be greater than previous reading';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Category selection
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tariff Category',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: InputDecoration(
                          labelText: 'Select Category',
                          border: OutlineInputBorder(),
                        ),
                        items: _categories.entries.map((entry) {
                          return DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedCategory = value;
                            });
                            _loadDefaultTariff();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),

              // Calculate button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isCalculating ? null : _calculateBill,
                  child: _isCalculating
                      ? CircularProgressIndicator()
                      : Text(
                          'Calculate Bill',
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),
              SizedBox(height: 20),

              // Bill result
              if (_billResult != null && _selectedTariff != null) ...[
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bill Summary',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        SizedBox(height: 15),
                        Text('Category: ${_billResult!.category}'),
                        Text('Units Consumed: ${_billResult!.units.toStringAsFixed(2)} kWh'),
                        SizedBox(height: 10),
                        Divider(),
                        SizedBox(height: 10),
                        Text('Energy Charges: ₹${_billResult!.energyCharges.toStringAsFixed(2)}'),
                        Text('Fixed Charges: ₹${_billResult!.fixedCharges.toStringAsFixed(2)}'),
                        Text('Meter Rent: ₹${_billResult!.meterRent.toStringAsFixed(2)}'),
                        Text('Electricity Duty: ₹${_billResult!.electricityDuty.toStringAsFixed(2)}'),
                        Text('FAC/PAC: ₹${_billResult!.fppac.toStringAsFixed(2)}'),
                        if (_billResult!.gst > 0)
                          Text('GST: ₹${_billResult!.gst.toStringAsFixed(2)}'),
                        SizedBox(height: 10),
                        Divider(),
                        SizedBox(height: 10),
                        Text(
                          'Total Payable: ₹${_billResult!.totalPayable.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _generateBillPdf,
                            child: _isLoading
                                ? CircularProgressIndicator()
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.picture_as_pdf),
                                      SizedBox(width: 10),
                                      Text('Generate PDF Bill'),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // Slab breakdown
              if (_billResult != null && _billResult!.slabBreakdown.isNotEmpty) ...[
                SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Slab-wise Breakdown',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        SizedBox(height: 10),
                        DataTable(
                          columns: [
                            DataColumn(label: Text('Slab')),
                            DataColumn(label: Text('Units')),
                            DataColumn(label: Text('Rate')),
                            DataColumn(label: Text('Amount')),
                          ],
                          rows: _billResult!.slabBreakdown.map((slab) {
                            return DataRow(
                              cells: [
                                DataCell(Text('${slab.from}-${slab.to}')),
                                DataCell(Text('${slab.units.toStringAsFixed(2)}')),
                                DataCell(Text('₹${slab.rate.toStringAsFixed(2)}')),
                                DataCell(Text('₹${slab.amount.toStringAsFixed(2)}')),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
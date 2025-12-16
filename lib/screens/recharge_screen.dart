import 'package:flutter/material.dart';
import '../services/auth_service_mock.dart';
import '../services/billing_service.dart';

class RechargeScreen extends StatefulWidget {
  final AuthServiceMock authService;

  RechargeScreen({required this.authService});

  @override
  _RechargeScreenState createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customAmountController = TextEditingController();
  String _selectedPredefinedUnit = '20';
  bool _isCustomAmount = false;
  bool _isLoading = false;
  String _generatedToken = '';
  double _rechargeAmount = 0.0;

  // Predefined units as specified in the guide
  final List<String> _predefinedUnits = ['20', '40', '80', '100'];

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  Future<void> _processRecharge() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Calculate amount based on selected option
      double units = 0.0;
      if (_isCustomAmount) {
        final amountText = _customAmountController.text.trim();
        if (amountText.isEmpty) {
          throw Exception('Please enter a valid amount');
        }
        _rechargeAmount = double.tryParse(amountText) ?? 0.0;
        if (_rechargeAmount <= 0) {
          throw Exception('Please enter a valid amount');
        }
        // For custom amount, we'll assume a default rate of ₹10 per unit for calculation
        units = _rechargeAmount / 10.0;
      } else {
        units = double.tryParse(_selectedPredefinedUnit) ?? 0.0;
        // Calculate amount based on domestic tariff rate (simplified)
        _rechargeAmount = units * 5.0; // Approximate rate
      }

      // Simulate processing delay
      await Future.delayed(Duration(seconds: 2));

      // Generate 16-digit prepaid token
      final token = BillingService.generatePrepaidToken();

      if (mounted) {
        setState(() {
          _generatedToken = token;
          _isLoading = false;
        });

        // Show success dialog
        _showSuccessDialog(units, _rechargeAmount, token);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing recharge: $e')),
        );
      }
    }
  }

  void _showSuccessDialog(double units, double amount, String token) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Recharge Successful'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Units Recharged: ${units.toStringAsFixed(2)} kWh'),
              Text('Amount: ₹${amount.toStringAsFixed(2)}'),
              SizedBox(height: 10),
              Text('Prepaid Token:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(token, style: TextStyle(fontFamily: 'monospace')),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate back to home
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final household = widget.authService.currentHousehold;

    return Scaffold(
      appBar: AppBar(
        title: Text('Recharge'),
      ),
      body: Padding(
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
                        Text('Current Balance: ₹${household.currentBalance.toStringAsFixed(2)}'),
                        Text('Units Available: ${household.currentUnits.toStringAsFixed(2)} kWh'),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
              ],

              // Recharge options
              Text(
                'Select Recharge Option',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 15),

              // Predefined units option
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Predefined Units',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Radio<bool>(
                            value: false,
                            groupValue: _isCustomAmount,
                            onChanged: (value) {
                              setState(() {
                                _isCustomAmount = false;
                              });
                            },
                          ),
                          Text('Select from predefined units'),
                        ],
                      ),
                      if (!_isCustomAmount) ...[
                        SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _predefinedUnits.map((unit) {
                            return ChoiceChip(
                              label: Text('$unit kWh'),
                              selected: _selectedPredefinedUnit == unit,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedPredefinedUnit = unit;
                                });
                              },
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Approximate Amount: ₹${(double.parse(_selectedPredefinedUnit) * 5).toStringAsFixed(2)}',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 15),

              // Custom amount option
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Custom Amount',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Radio<bool>(
                            value: true,
                            groupValue: _isCustomAmount,
                            onChanged: (value) {
                              setState(() {
                                _isCustomAmount = true;
                              });
                            },
                          ),
                          Text('Enter custom amount'),
                        ],
                      ),
                      if (_isCustomAmount) ...[
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _customAmountController,
                          decoration: InputDecoration(
                            labelText: 'Amount in ₹',
                            prefixText: '₹ ',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (_isCustomAmount && (value == null || value.isEmpty)) {
                              return 'Please enter an amount';
                            }
                            if (_isCustomAmount) {
                              final amount = double.tryParse(value!);
                              if (amount == null || amount <= 0) {
                                return 'Please enter a valid amount';
                              }
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),

              // Recharge button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _processRecharge,
                  child: _isLoading
                      ? CircularProgressIndicator()
                      : Text(
                          'Process Recharge',
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),

              // Generated token display
              if (_generatedToken.isNotEmpty) ...[
                SizedBox(height: 20),
                Card(
                  color: Colors.green.shade50,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recharge Successful!',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text('Your 16-digit prepaid token:'),
                        SizedBox(height: 5),
                        Text(
                          _generatedToken,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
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
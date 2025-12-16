import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:provider/provider.dart';

import '../../core/app_export.dart';
import '../../providers/app_provider.dart';
import '../../services/mock_data_service.dart';
import '../../models/household.dart';

class HouseholdSetupScreen extends StatefulWidget {
  const HouseholdSetupScreen({Key? key}) : super(key: key);

  @override
  State<HouseholdSetupScreen> createState() => _HouseholdSetupScreenState();
}

class _HouseholdSetupScreenState extends State<HouseholdSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _caNumberController = TextEditingController();
  final _meterNumberController = TextEditingController();
  final _flatNumberController = TextEditingController();
  final _buildingIdController = TextEditingController();
  String _tariffType = 'Domestic';
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _caNumberController.dispose();
    _meterNumberController.dispose();
    _flatNumberController.dispose();
    _buildingIdController.dispose();
    super.dispose();
  }

  Future<void> _saveHousehold() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      
      if (appProvider.currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Create new household in mock data
      final newHousehold = Household(
        id: 'household_${MockDataService.mockHouseholds.length + 1}',
        userId: appProvider.currentUser!.uid,
        buildingId: _buildingIdController.text.trim(),
        flatNumber: _flatNumberController.text.trim(),
        meterNumber: _meterNumberController.text.trim(),
        caNumber: _caNumberController.text.trim(),
        connectedLoadKW: 5.0,
        tariffType: _tariffType,
        currentBalance: 0.0,
        currentBalanceKWh: 0.0,
        lastReading: 0.0,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add to mock households
      MockDataService.mockHouseholds.add(newHousehold);

      // Refresh app provider data to load the new household
      await appProvider.refreshUserData();

      // Navigate to home dashboard
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home-dashboard',
          (route) => false,
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to save household: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Household Setup',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 2.0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BESCOM Household Information',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Please provide your BESCOM account details',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              SizedBox(height: 4.h),

              if (_errorMessage.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(4.w),
                  margin: EdgeInsets.only(bottom: 3.h),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(3.w),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error,
                        color: Theme.of(context).colorScheme.error,
                        size: 5.w,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: Theme.of(context)
                              .textTheme.bodySmall
                              ?.copyWith(
                            color:
                                Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // CA Number
                    TextFormField(
                      controller: _caNumberController,
                      decoration: InputDecoration(
                        labelText: 'BESCOM CA Number*',
                        hintText: 'Enter your Consumer Account Number',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(3.w),
                        ),
                        prefixIcon: Icon(Icons.account_balance),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter CA number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 2.h),

                    // Meter Number
                    TextFormField(
                      controller: _meterNumberController,
                      decoration: InputDecoration(
                        labelText: 'Meter Number*',
                        hintText: 'Enter your Meter Number',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(3.w),
                        ),
                        prefixIcon: Icon(Icons.flash_on),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter meter number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 2.h),

                    // Flat Number
                    TextFormField(
                      controller: _flatNumberController,
                      decoration: InputDecoration(
                        labelText: 'Flat/Unit Number*',
                        hintText: 'Enter your Flat/Unit Number',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(3.w),
                        ),
                        prefixIcon: Icon(Icons.apartment),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter flat number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 2.h),

                    // Building ID
                    TextFormField(
                      controller: _buildingIdController,
                      decoration: InputDecoration(
                        labelText: 'Building ID',
                        hintText: 'Enter your Building ID (optional)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(3.w),
                        ),
                        prefixIcon: Icon(Icons.business),
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Tariff Type
                    DropdownButtonFormField<String>(
                      initialValue: _tariffType,
                      decoration: InputDecoration(
                        labelText: 'Tariff Type*',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(3.w),
                        ),
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'Domestic',
                          child: Text('Domestic (Residential)'),
                        ),
                        DropdownMenuItem(
                          value: 'Commercial',
                          child: Text('Commercial'),
                        ),
                        DropdownMenuItem(
                          value: 'Industrial',
                          child: Text('Industrial'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _tariffType = value;
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select tariff type';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 4.h),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 6.h,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveHousehold,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(3.w),
                          ),
                        ),
                        child: _isLoading
                            ? CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).colorScheme.onPrimary,
                                ),
                              )
                            : Text(
                                'Save & Continue',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                  color: Theme.of(context).colorScheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
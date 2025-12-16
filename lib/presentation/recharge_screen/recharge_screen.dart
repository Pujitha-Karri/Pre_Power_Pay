import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../services/recharge_service.dart';
import '../../services/mock_data_service.dart';
// import '../../services/upi_service.dart'; // Commented out due to build issues
import './widgets/balance_reminder_card.dart';
import './widgets/custom_amount_section.dart';
import './widgets/payment_method_selector.dart';
import './widgets/predefined_unit_button.dart';
import './widgets/proceed_to_pay_button.dart';
// import './widgets/transaction_success_dialog.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({Key? key}) : super(key: key);

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  final TextEditingController _customAmountController = TextEditingController();

  String _selectedRechargeType = ''; // 'predefined' or 'custom'
  int _selectedUnits = 0;
  String _selectedPaymentMethod = 'upi';
  String _customEquivalentUnits = '';
  bool _isLoading = false;
  String _householdId = '';
  double _currentBalance = 0.0;
  double _currentUnits = 0.0;
  final AuthService _authService = AuthService();
  final RechargeService _rechargeService = RechargeService();
  // final UpiService _upiService = UpiService(); // Commented out due to build issues

  // Predefined unit options with pricing - will be loaded from mock data
  List<Map<String, dynamic>> _predefinedUnits = [];

  @override
  void initState() {
    super.initState();
    _customAmountController.addListener(_calculateEquivalentUnits);
    _loadUserData();
    _loadRechargePacks();
  }

  @override
  void dispose() {
    _customAmountController.removeListener(_calculateEquivalentUnits);
    _customAmountController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    User? currentUser = _authService.currentUser;
    if (currentUser != null) {
      // Get household data from mock service
      final household = MockDataService.getHouseholdByUserId(currentUser.uid);
      
      if (household != null) {
        setState(() {
          _householdId = household.id;
          _currentBalance = household.currentBalance;
          _currentUnits = household.currentBalanceKWh;
        });
      }
    }
  }

  Future<void> _loadRechargePacks() async {
    try {
      // Load from mock data instead of Firebase
      List<Map<String, dynamic>> packs = MockDataService.getRechargePacks();
      if (packs.isNotEmpty) {
        setState(() {
          _predefinedUnits = packs.map((pack) {
            return {
              'id': pack['id'],
              'units': pack['units'],
              'price': '₹ ${pack['totalPrice'].toStringAsFixed(0)}',
              'pack': pack,
            };
          }).toList();
        });
      }
    } catch (e) {
      // Use default packs if loading fails
      print('Failed to load recharge packs: $e');
      setState(() {
        _predefinedUnits = [
          {'units': 20, 'price': '₹ 400'},
          {'units': 40, 'price': '₹ 800'},
          {'units': 80, 'price': '₹ 1,600'},
          {'units': 100, 'price': '₹ 2,000'},
        ];
      });
    }
  }

  void _calculateEquivalentUnits() {
    final String amount = _customAmountController.text;
    if (amount.isNotEmpty) {
      final double amountValue = double.tryParse(amount) ?? 0;
      final double units = amountValue / 20; // ₹20 per unit rate
      setState(() {
        _customEquivalentUnits = '${units.toStringAsFixed(1)} kWh';
      });
    } else {
      setState(() {
        _customEquivalentUnits = '';
      });
    }
  }

  void _selectPredefinedUnit(int units) {
    setState(() {
      _selectedRechargeType = 'predefined';
      _selectedUnits = units;
      _customAmountController.clear();
      _customEquivalentUnits = '';
    });
  }

  void _selectCustomAmount() {
    setState(() {
      _selectedRechargeType = 'custom';
      _selectedUnits = 0;
    });
  }

  void _selectPaymentMethod(String method) {
    setState(() {
      _selectedPaymentMethod = method;
    });
  }

  String _getSelectedAmount() {
    if (_selectedRechargeType == 'predefined' && _selectedUnits > 0) {
      final selectedUnit = _predefinedUnits.firstWhere(
        (unit) => unit['units'] == _selectedUnits,
        orElse: () => {'price': ''},
      );
      return selectedUnit['price'] ?? '';
    } else if (_selectedRechargeType == 'custom' &&
        _customAmountController.text.isNotEmpty) {
      return '₹ ${_customAmountController.text}';
    }
    return '';
  }

  bool _canProceedToPay() {
    return (_selectedRechargeType == 'predefined' && _selectedUnits > 0) ||
        (_selectedRechargeType == 'custom' &&
            _customAmountController.text.isNotEmpty);
  }

  Future<void> _processPayment() async {
    if (!_canProceedToPay()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      User? currentUser = _authService.currentUser;
      if (currentUser == null || _householdId.isEmpty) {
        throw Exception('User not authenticated');
      }

      double amount = 0;
      double units = 0;

      if (_selectedRechargeType == 'predefined' && _selectedUnits > 0) {
        // Find the selected pack
        final selectedPack = _predefinedUnits.firstWhere(
          (unit) => unit['units'] == _selectedUnits,
        );
        if (selectedPack.containsKey('pack')) {
          Map<String, dynamic> packData = selectedPack['pack'];
          amount = packData['totalPrice'].toDouble();
          units = packData['units'].toDouble();
        } else {
          // Fallback calculation
          amount = _selectedUnits * 20.0; // ₹20 per unit
          units = _selectedUnits.toDouble();
        }
      } else if (_selectedRechargeType == 'custom' &&
          _customAmountController.text.isNotEmpty) {
        amount = double.parse(_customAmountController.text);
        units = amount / 20.0; // ₹20 per unit
      }

      // Process recharge through mock service
      final transaction = MockDataService.processRecharge(
        householdId: _householdId,
        userId: currentUser.uid,
        amount: amount,
        units: units,
        paymentMethod: _selectedPaymentMethod,
      );

      // Update local balance
      setState(() {
        _currentBalance += amount;
        _currentUnits += units;
      });

      // Navigate to payment success screen
      if (mounted) {
        Navigator.pushNamed(
          context,
          '/payment-success',
          arguments: {
            'amount': '₹ ${amount.toStringAsFixed(2)}',
            'units': '${units.toStringAsFixed(2)} kWh',
            'token': transaction['id'].substring(0, 8).toUpperCase(),
          },
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed: ${e.toString()}')),
      );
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
          'Recharge',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 2.0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: Theme.of(context).colorScheme.onPrimary,
            size: 6.w,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/transaction-history-screen'),
            icon: CustomIconWidget(
              iconName: 'history',
              color: Theme.of(context).colorScheme.onPrimary,
              size: 6.w,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),

              // Balance reminder card
              BalanceReminderCard(
                currentBalance: '₹ ${_currentBalance.toStringAsFixed(2)}',
                currentUnits: '${_currentUnits.toStringAsFixed(2)} kWh',
              ),

              SizedBox(height: 3.h),

              // Predefined units section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  'Quick Recharge',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              SizedBox(height: 2.h),

              // Predefined unit buttons grid
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 3.w,
                    mainAxisSpacing: 2.h,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: _predefinedUnits.length,
                  itemBuilder: (context, index) {
                    final unit = _predefinedUnits[index];
                    return PredefinedUnitButton(
                      units: unit['units'],
                      price: unit['price'],
                      isSelected: _selectedRechargeType == 'predefined' &&
                          _selectedUnits == unit['units'],
                      onTap: () => _selectPredefinedUnit(unit['units']),
                    );
                  },
                ),
              ),

              SizedBox(height: 3.h),

              // Custom amount section
              CustomAmountSection(
                controller: _customAmountController,
                equivalentUnits: _customEquivalentUnits,
                isSelected: _selectedRechargeType == 'custom',
                onTap: _selectCustomAmount,
              ),

              SizedBox(height: 3.h),

              // Payment method selector
              PaymentMethodSelector(
                selectedMethod: _selectedPaymentMethod,
                onMethodSelected: _selectPaymentMethod,
              ),

              SizedBox(height: 3.h),

              // Proceed to pay button
              ProceedToPayButton(
                isEnabled: _canProceedToPay(),
                isLoading: _isLoading,
                amount: _getSelectedAmount(),
                onPressed: _processPayment,
              ),

              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
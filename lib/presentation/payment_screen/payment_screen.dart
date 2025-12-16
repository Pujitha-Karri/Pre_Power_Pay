import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';

class PaymentScreen extends StatefulWidget {
  final String amount;
  final String units;
  final String selectedPaymentMethod;

  const PaymentScreen({
    Key? key,
    required this.amount,
    required this.units,
    required this.selectedPaymentMethod,
  }) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isProcessing = false;
  String _paymentStatus = '';

  @override
  void initState() {
    super.initState();
    _processPayment();
  }

  Future<void> _processPayment() async {
    setState(() {
      _isProcessing = true;
      _paymentStatus = 'Processing payment...';
    });

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 3));

    // Simulate successful payment
    setState(() {
      _isProcessing = false;
      _paymentStatus = 'Payment successful!';
    });

    // Generate token after successful payment
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      // Navigate to success screen with token
      final String token = _generateToken();
      Navigator.pushReplacementNamed(
        context,
        '/payment-success',
        arguments: {
          'amount': widget.amount,
          'units': widget.units,
          'token': token,
        },
      );
    }
  }

  String _generateToken() {
    // Generate a 16-digit token
    final random = DateTime.now().millisecondsSinceEpoch.toString();
    final token = random.substring(random.length - 16);
    return token.replaceAllMapped(
      RegExp(r'(.{4})'),
      (match) => '${match.group(1)}-',
    ).substring(0, 19); // Remove last dash
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Processing Payment',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 2.0,
        centerTitle: true,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: Theme.of(context).colorScheme.onPrimary,
            size: 6.w,
          ),
          onPressed: _isProcessing
              ? null
              : () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Processing animation
              Container(
                width: 20.w,
                height: 20.w,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: _isProcessing
                    ? CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.primary,
                        strokeWidth: 4,
                      )
                    : Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.secondary,
                        size: 20.w,
                      ),
              ),
              SizedBox(height: 3.h),
              
              // Status text
              Text(
                _paymentStatus,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 2.h),
              
              // Payment details
              Container(
                width: 80.w,
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildDetailRow('Amount', widget.amount),
                    _buildDetailRow('Units', widget.units),
                    _buildDetailRow('Payment Method', widget.selectedPaymentMethod),
                  ],
                ),
              ),
              SizedBox(height: 3.h),
              
              // Cancel button (only shown when processing)
              if (_isProcessing)
                SizedBox(
                  width: 60.w,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Theme.of(context).colorScheme.error),
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
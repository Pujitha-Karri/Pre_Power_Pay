import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../services/connectivity_service.dart';
import '../../services/mock_auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../models/household.dart';
import './widgets/registration_form_widget.dart';
import './widgets/registration_header_widget.dart';
import './widgets/registration_success_widget.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _bescomNumberController = TextEditingController();
  final TextEditingController _meterNumberController = TextEditingController();

  bool _isTermsAccepted = false;
  bool _isLoading = false;
  bool _isRegistrationComplete = false;
  String _errorMessage = '';
  final AuthService _authService = AuthService();
  final ConnectivityService _connectivityService = ConnectivityService();
  final MockAuthService _mockAuthService = MockAuthService();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _bescomNumberController.dispose();
    _meterNumberController.dispose();
    super.dispose();
  }

  bool _isFormValid() {
    return _formKey.currentState?.validate() == true && _isTermsAccepted;
  }

  Future<void> _createAccount() async {
    if (!_isFormValid()) {
      setState(() {
        _errorMessage = 'Please fill all fields correctly and accept terms';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    // For mock implementation, skip connectivity check
    // try {
    //   bool hasInternet = await _connectivityService.hasInternetConnection();
    //   if (!hasInternet) {
    //     setState(() {
    //       _isLoading = false;
    //       _errorMessage = 'No internet connection. Please check your network settings and try again.';
    //     });
    //     return;
    //   }
    // } catch (e) {
    //   // If we can't check connectivity, proceed with registration but inform user
    //   print('Could not check connectivity: $e');
    // }

    try {
      final email = _emailController.text.trim();
      final phone = _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
      final password = _passwordController.text;

      // Create user with Mock Authentication
      final user = await _mockAuthService.signUpWithEmail(
        email: email.toLowerCase(),
        password: password,
        name: _fullNameController.text.trim(),
      );

      if (user != null) {
        // For mock implementation, we don't need to update Firestore
        // Create initial household document in mock data
        final newHousehold = Household(
          id: 'household_${MockDataService.mockHouseholds.length + 1}',
          userId: user.uid,
          buildingId: '',
          flatNumber: '',
          meterNumber: _meterNumberController.text.trim(),
          caNumber: _bescomNumberController.text.trim(),
          connectedLoadKW: 0.0,
          tariffType: 'Domestic',
          currentBalance: 0.0,
          currentBalanceKWh: 0.0,
          lastReading: 0.0,
          isActive: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        // Add to mock households
        MockDataService.mockHouseholds.add(newHousehold);

        // Save user data
        final userManager = await UserManager.getInstance();
        final token = 'token_${user.uid}_${DateTime.now().millisecondsSinceEpoch}';
        await userManager.saveUserData(
          email: email.toLowerCase(),
          name: _fullNameController.text.trim(),
          avatar: 'https://img.rocket.new/generatedImages/rocket_gen_img_1b13c24a7-1762249012963.png',
          balance: 0.0,
          units: 0.0,
          token: token,
        );

        // Save additional data to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('has_seen_onboarding', true);

        // Registration success
        setState(() {
          _isLoading = false;
          _isRegistrationComplete = true;
        });

        // Auto-navigate to dashboard after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/home-dashboard',
              (route) => false,
            );
          }
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        // More specific error messages based on exception type
        if (e.toString().contains('already registered')) {
          _errorMessage = 'An account with this email already exists. Please try logging in.';
        } else if (e.toString().contains('invalid-email')) {
          _errorMessage = 'The email address is invalid.';
        } else {
          _errorMessage = 'Registration failed. Please try again. Error: ${e.toString()}';
        }
      });
    }
  }

  void _navigateToLogin() {
    Navigator.pushReplacementNamed(context, '/login-screen');
  }

  void _navigateToDashboard() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home-dashboard',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: _isRegistrationComplete
            ? RegistrationSuccessWidget(
                userName: _fullNameController.text.trim(),
                onContinue: _navigateToDashboard,
              )
            : Stack(
                children: [
                  // Back Button
                  Positioned(
                    top: 2.h,
                    left: 4.w,
                    child: IconButton(
                      onPressed: _navigateToLogin,
                      icon: CustomIconWidget(
                        iconName: 'arrow_back',
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 6.w,
                      ),
                    ),
                  ),

                  // Main Content
                  SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Column(
                      children: [
                        SizedBox(height: 8.h),

                        // Header
                        const RegistrationHeaderWidget(),

                        // Error Message
                        if (_errorMessage.isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(4.w),
                            margin: EdgeInsets.only(bottom: 3.h),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.error
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(3.w),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.error
                                    .withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'error',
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

                        // Registration Form
                        RegistrationFormWidget(
                          formKey: _formKey,
                          fullNameController: _fullNameController,
                          emailController: _emailController,
                          phoneController: _phoneController,
                          passwordController: _passwordController,
                          confirmPasswordController: _confirmPasswordController,
                          bescomNumberController: _bescomNumberController,
                          meterNumberController: _meterNumberController,
                          isTermsAccepted: _isTermsAccepted,
                          onTermsChanged: (value) {
                            setState(() {
                              _isTermsAccepted = value ?? false;
                              if (_errorMessage.isNotEmpty) {
                                _errorMessage = '';
                              }
                            });
                          },
                          onCreateAccount: _createAccount,
                          isLoading: _isLoading,
                        ),

                        SizedBox(height: 4.h),

                        // Login Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                            GestureDetector(
                              onTap: _navigateToLogin,
                              child: Text(
                                'Sign In',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 4.h),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
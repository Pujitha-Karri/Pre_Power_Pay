import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../services/mock_auth_service.dart';
import '../../services/mock_data_service.dart';
// import '../../theme/app_theme.dart';
import './widgets/login_form_widget.dart';
import './widgets/login_header_widget.dart';
import './widgets/signup_link_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  String? _errorMessage;
  final AuthService _authService = AuthService();
  final MockAuthService _mockAuthService = MockAuthService();

  Future<void> _handleLogin(String email, String password) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Use mock authentication for demo purposes
      final user = await _mockAuthService.signInWithEmailAndPassword(
        email: email.toLowerCase(),
        password: password,
      );

      if (user != null) {
        // Get household data from mock service
        final household = MockDataService.getHouseholdByUserId(user.uid);

        double balance = 0.0;
        double units = 0.0;
        
        if (household != null) {
          balance = household.currentBalance;
          units = household.currentBalanceKWh;
        }

        // Save user data and token
        final userManager = await UserManager.getInstance();
        final token = 'token_${user.uid}_${DateTime.now().millisecondsSinceEpoch}';
        await userManager.saveUserData(
          email: user.email,
          name: user.name,
          avatar: 'https://img.rocket.new/generatedImages/rocket_gen_img_1b13c24a7-1762249012963.png',
          balance: balance,
          units: units,
          token: token,
        );

        // Save additional data to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('has_seen_onboarding', true);

        // Success - provide haptic feedback
        HapticFeedback.lightImpact();

        // Navigate to home dashboard
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home-dashboard');
        }
      } else {
        throw Exception('User data not found');
      }
    } catch (e) {
      HapticFeedback.mediumImpact();
      setState(() {
        _errorMessage = 'Login failed: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorSnackBar() {
    if (_errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage!),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(4.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(3.w),
          ),
        ),
      );
    }
  }

  @override
  void didUpdateWidget(LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showErrorSnackBar();
        setState(() {
          _errorMessage = null;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            // Dismiss keyboard when tapping outside
            FocusScope.of(context).unfocus();
          },
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: IntrinsicHeight(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Column(
                    children: [
                      SizedBox(height: 8.h),

                      // Header with logo and welcome text
                      const LoginHeaderWidget(),

                      SizedBox(height: 6.h),

                      // Login form
                      LoginFormWidget(
                        onLogin: _handleLogin,
                        isLoading: _isLoading,
                      ),

                      const Spacer(),

                      // Sign up link
                      SignupLinkWidget(
                        onSignupTap: () {
                          Navigator.pushNamed(context, '/registration-screen');
                        },
                      ),

                      SizedBox(height: 2.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
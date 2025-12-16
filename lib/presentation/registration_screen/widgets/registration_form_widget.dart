import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RegistrationFormWidget extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController bescomNumberController;
  final TextEditingController meterNumberController;
  final bool isTermsAccepted;
  final ValueChanged<bool?> onTermsChanged;
  final VoidCallback onCreateAccount;
  final bool isLoading;

  const RegistrationFormWidget({
    super.key,
    required this.formKey,
    required this.fullNameController,
    required this.emailController,
    required this.phoneController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.bescomNumberController,
    required this.meterNumberController,
    required this.isTermsAccepted,
    required this.onTermsChanged,
    required this.onCreateAccount,
    required this.isLoading,
  });

  @override
  State<RegistrationFormWidget> createState() => _RegistrationFormWidgetState();
}

class _RegistrationFormWidgetState extends State<RegistrationFormWidget> {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String _passwordStrength = '';
  Color _passwordStrengthColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    widget.passwordController.addListener(_checkPasswordStrength);
  }

  @override
  void dispose() {
    widget.passwordController.removeListener(_checkPasswordStrength);
    super.dispose();
  }

  void _checkPasswordStrength() {
    final password = widget.passwordController.text;
    if (password.isEmpty) {
      setState(() {
        _passwordStrength = '';
        _passwordStrengthColor = Colors.grey;
      });
      return;
    }

    int strength = 0;
    if (password.length >= 8) strength++;
    if (password.contains(RegExp(r'[A-Z]'))) strength++;
    if (password.contains(RegExp(r'[a-z]'))) strength++;
    if (password.contains(RegExp(r'[0-9]'))) strength++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength++;

    setState(() {
      switch (strength) {
        case 0:
        case 1:
          _passwordStrength = 'Weak';
          _passwordStrengthColor = Theme.of(context).colorScheme.error;
          break;
        case 2:
        case 3:
          _passwordStrength = 'Medium';
          _passwordStrengthColor = Colors.orange;
          break;
        case 4:
        case 5:
          _passwordStrength = 'Strong';
          _passwordStrengthColor = Theme.of(context).colorScheme.secondary;
          break;
      }
    });
  }

  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 2) {
      return 'Full name must be at least 2 characters';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Full name can only contain letters and spaces';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final phoneNumber = value.replaceAll(RegExp(r'[^\d]'), '');
    if (phoneNumber.length != 10) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters long';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != widget.passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? _validateBescomNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'BESCOM number is required';
    }
    // BESCOM numbers typically have a specific format, e.g., CA-XXXXXX
    if (!RegExp(r'^[A-Z0-9\-]+$').hasMatch(value.trim())) {
      return 'Please enter a valid BESCOM number';
    }
    return null;
  }

  String? _validateMeterNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Meter number is required';
    }
    // Meter numbers typically contain alphanumeric characters
    if (!RegExp(r'^[A-Z0-9]+$').hasMatch(value.trim())) {
      return 'Please enter a valid meter number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Full Name Field
          TextFormField(
            controller: widget.fullNameController,
            decoration: InputDecoration(
              labelText: 'Full Name',
              hintText: 'Enter your full name',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'person',
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
              ),
            ),
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            validator: _validateFullName,
            onChanged: (value) {
              if (widget.formKey.currentState != null) {
                widget.formKey.currentState!.validate();
              }
            },
          ),
          SizedBox(height: 2.h),

          // Email Field
          TextFormField(
            controller: widget.emailController,
            decoration: InputDecoration(
              labelText: 'Email Address',
              hintText: 'Enter your email address',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'email',
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
              ),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: _validateEmail,
            onChanged: (value) {
              if (widget.formKey.currentState != null) {
                widget.formKey.currentState!.validate();
              }
            },
          ),
          SizedBox(height: 2.h),

          // Phone Number Field
          TextFormField(
            controller: widget.phoneController,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              hintText: 'Enter your phone number',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'phone',
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
              ),
              prefixText: '+91 ',
            ),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: _validatePhone,
            onChanged: (value) {
              if (widget.formKey.currentState != null) {
                widget.formKey.currentState!.validate();
              }
            },
          ),
          SizedBox(height: 2.h),

          // BESCOM Number Field
          TextFormField(
            controller: widget.bescomNumberController,
            decoration: InputDecoration(
              labelText: 'BESCOM Number',
              hintText: 'Enter your BESCOM number (e.g., CA-123456)',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'home',
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
              ),
            ),
            textInputAction: TextInputAction.next,
            validator: _validateBescomNumber,
            onChanged: (value) {
              if (widget.formKey.currentState != null) {
                widget.formKey.currentState!.validate();
              }
            },
          ),
          SizedBox(height: 2.h),

          // Meter Number Field
          TextFormField(
            controller: widget.meterNumberController,
            decoration: InputDecoration(
              labelText: 'Meter Number',
              hintText: 'Enter your meter number',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'bolt',
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
              ),
            ),
            textInputAction: TextInputAction.next,
            validator: _validateMeterNumber,
            onChanged: (value) {
              if (widget.formKey.currentState != null) {
                widget.formKey.currentState!.validate();
              }
            },
          ),
          SizedBox(height: 2.h),

          // Password Field
          TextFormField(
            controller: widget.passwordController,
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'lock',
                  color: AppTheme.light.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
              ),
              suffixIcon: IconButton(
                icon: CustomIconWidget(
                  iconName:
                      _isPasswordVisible ? 'visibility_off' : 'visibility',
                  color: AppTheme.light.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              ),
            ),
            obscureText: !_isPasswordVisible,
            textInputAction: TextInputAction.next,
            validator: _validatePassword,
            onChanged: (value) {
              if (widget.formKey.currentState != null) {
                widget.formKey.currentState!.validate();
              }
            },
          ),

          // Password Strength Indicator
          if (_passwordStrength.isNotEmpty) ...[
            SizedBox(height: 1.h),
            Row(
              children: [
                Text(
                  'Password Strength: ',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  _passwordStrength,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _passwordStrengthColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 2.h),

          // Confirm Password Field
          TextFormField(
            controller: widget.confirmPasswordController,
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              hintText: 'Re-enter your password',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'lock',
                  color: AppTheme.light.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
              ),
              suffixIcon: IconButton(
                icon: CustomIconWidget(
                  iconName: _isConfirmPasswordVisible
                      ? 'visibility_off'
                      : 'visibility',
                  color: AppTheme.light.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
                onPressed: () {
                  setState(() {
                    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                  });
                },
              ),
            ),
            obscureText: !_isConfirmPasswordVisible,
            textInputAction: TextInputAction.done,
            validator: _validateConfirmPassword,
            onChanged: (value) {
              if (widget.formKey.currentState != null) {
                widget.formKey.currentState!.validate();
              }
            },
          ),
          SizedBox(height: 3.h),

          // Terms and Conditions Checkbox
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: widget.isTermsAccepted,
                onChanged: widget.onTermsChanged,
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => widget.onTermsChanged(!widget.isTermsAccepted),
                  child: Padding(
                    padding: EdgeInsets.only(top: 3.w),
                    child: RichText(
                      text: TextSpan(
                        style: Theme.of(context).textTheme.bodyMedium,
                        children: [
                          const TextSpan(text: 'I agree to the '),
                          TextSpan(
                            text: 'Terms and Conditions',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),

          // Create Account Button
          SizedBox(
            height: 7.h,
            child: ElevatedButton(
              onPressed: widget.isLoading || !widget.isTermsAccepted
                  ? null
                  : widget.onCreateAccount,
              child: widget.isLoading
                  ? SizedBox(
                      height: 5.w,
                      width: 5.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : Text(
                      'Create Account',
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

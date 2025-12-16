import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LoginHeaderWidget extends StatelessWidget {
  const LoginHeaderWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // App Logo
        Container(
          width: 25.w,
          height: 25.w,
          child: CustomImageWidget(
            imageUrl: 'assets/images/p3_logo-1762599681403.jpg',
            width: 25.w,
            height: 25.w,
            fit: BoxFit.contain,
            semanticLabel: 'Prepaid Power Pay Logo',
          ),
        ),

        SizedBox(height: 3.h),

        // Welcome Text
        Text(
          'Welcome Back',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 1.h),

        // Subtitle
        Text(
          'Sign in to manage your prepaid electricity account',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
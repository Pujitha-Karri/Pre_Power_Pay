import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RegistrationHeaderWidget extends StatelessWidget {
  const RegistrationHeaderWidget({super.key});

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
          'Create Account',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 1.h),

        // Subtitle
        Text(
          'Join thousands of users managing their prepaid electricity with ease',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 4.h),
      ],
    );
  }
}

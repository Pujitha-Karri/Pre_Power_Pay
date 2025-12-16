import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ActionButtonsWidget extends StatelessWidget {
  final VoidCallback onQuickRecharge;
  final VoidCallback onViewHistory;

  const ActionButtonsWidget({
    Key? key,
    required this.onQuickRecharge,
    required this.onViewHistory,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              context: context,
              title: 'Quick Recharge',
              subtitle: 'Add units instantly',
              icon: 'flash_on',
              color: Theme.of(context).colorScheme.secondary,
              onTap: onQuickRecharge,
              isPrimary: true,
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: _buildActionButton(
              context: context,
              title: 'View History',
              subtitle: 'Transaction details',
              icon: 'history',
              color: Theme.of(context).colorScheme.primary,
              onTap: onViewHistory,
              isPrimary: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String icon,
    required Color color,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: isPrimary ? color : Theme.of(context).colorScheme.surface,
          border: isPrimary ? null : Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(2.5.w),
                  decoration: BoxDecoration(
                    color: isPrimary
                        ? Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.2)
                        : color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: icon,
                    color: isPrimary ? Theme.of(context).colorScheme.onPrimary : color,
                    size: 5.w,
                  ),
                ),
                CustomIconWidget(
                  iconName: 'arrow_forward_ios',
                  color: isPrimary
                      ? Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.7)
                      : color.withValues(alpha: 0.7),
                  size: 3.w,
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isPrimary
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 0.5.h),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isPrimary
                    ? Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8)
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

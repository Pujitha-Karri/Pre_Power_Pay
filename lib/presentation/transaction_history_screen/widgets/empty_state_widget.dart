import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmptyStateWidget extends StatelessWidget {
  final bool isSearchResult;
  final VoidCallback? onRechargePressed;

  const EmptyStateWidget({
    Key? key,
    this.isSearchResult = false,
    this.onRechargePressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(6.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Illustration
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: isSearchResult ? 'search_off' : 'receipt_long',
                color: Theme.of(context).colorScheme.primary,
                size: 60,
              ),
            ),

            SizedBox(height: 4.h),

            // Title
            Text(
              isSearchResult ? 'No Results Found' : 'No Transactions Yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 2.h),

            // Description
            Text(
              isSearchResult
                  ? 'Try adjusting your search terms or filters to find what you\'re looking for.'
                  : 'Start by making your first electricity recharge to see your transaction history here.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 6.h),

            // Action button
            if (!isSearchResult && onRechargePressed != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onRechargePressed,
                  icon: CustomIconWidget(
                    iconName: 'add',
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 20,
                  ),
                  label: Text('Make Your First Recharge'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

            if (isSearchResult)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    // This would typically clear search/filters
                    // Implementation depends on parent widget
                  },
                  icon: CustomIconWidget(
                    iconName: 'clear_all',
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  label: Text('Clear Search'),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

            SizedBox(height: 4.h),

            // Additional tips for search results
            if (isSearchResult)
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'lightbulb',
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Search Tips',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    _buildSearchTip(
                        '• Search by token number (e.g., "TKN123456")'),
                    _buildSearchTip(
                        '• Search by amount (e.g., "500" or "₹500")'),
                    _buildSearchTip('• Search by date (e.g., "15/11/2024")'),
                    _buildSearchTip('• Use filters for better results'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchTip(String tip) {
    return Builder(
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(bottom: 1.h),
          child: Text(
            tip,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              height: 1.4,
            ),
          ),
        );
      },
    );
  }
}
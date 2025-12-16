import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:provider/provider.dart';

import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../providers/app_provider.dart';
import '../../widgets/balance_display_widget.dart';
import '../../widgets/quick_actions_widget.dart';
import '../../widgets/recent_transactions_widget.dart';
import '../../widgets/usage_chart_widget.dart';
import '../../services/mock_data_service.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({Key? key}) : super(key: key);

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  int _currentIndex = 0;
  bool _isRefreshing = false;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    // Load user data when the screen is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.loadUserData().then((_) {
        // Check if user has household, if not redirect to setup
        _checkHouseholdSetup(appProvider);
      });
    });
  }

  Future<void> _checkHouseholdSetup(AppProvider appProvider) async {
    // If user doesn't have a household, redirect to setup screen
    if (appProvider.currentHousehold == null && mounted) {
      Navigator.pushNamed(context, '/household-setup');
    }
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Load fresh data from mock service
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    await appProvider.refreshUserData();
    
    // Check household setup after refresh
    await _checkHouseholdSetup(appProvider);

    // Provide haptic feedback
    HapticFeedback.lightImpact();

    setState(() {
      _isRefreshing = false;
    });
  }

  void _navigateToRecharge() {
    Navigator.pushNamed(context, '/recharge-screen');
  }

  void _navigateToHistory() {
    Navigator.pushNamed(context, '/transaction-history-screen');
  }

  void _navigateToSettings() {
    Navigator.pushNamed(context, '/settings-screen');
  }

  void _navigateToProfile() {
    Navigator.pushNamed(context, '/profile-screen');
  }

  Future<void> _logout() async {
    await _authService.signOut();
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    await appProvider.logout();
    
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login-screen', (route) => false);
    }
  }

  void _showNotifications() {
    // Get notifications from mock service
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    if (appProvider.currentUser != null) {
      final notifications = MockDataService.getNotificationsByUserId(appProvider.currentUser!.uid);
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Notifications'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (notifications.isEmpty)
                Text('No notifications')
              else
                ...notifications.map((notification) => _buildNotificationItem(
                      notification['title'],
                      notification['message'],
                    )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildNotificationItem(String title, String subtitle) {
    return ListTile(
      leading: CustomIconWidget(
        iconName: 'notifications',
        color: Theme.of(context).colorScheme.primary,
        size: 5.w,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildHomeContent() {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        // If user doesn't have a household, show a message
        if (appProvider.currentHousehold == null) {
          return _buildNoHouseholdContent();
        }

        return RefreshIndicator(
          onRefresh: _handleRefresh,
          color: Theme.of(context).colorScheme.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with greeting and profile
                Container(
                  padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 1.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Good ${_getGreeting()}!',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                            Consumer<AppProvider>(
                              builder: (context, appProvider, child) {
                                final user = appProvider.currentUser;
                                return Text(
                                  user?.name ?? 'Guest User',
                                  style: Theme.of(context).textTheme.headlineSmall
                                      ?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Consumer<AppProvider>(
                            builder: (context, appProvider, child) {
                              return GestureDetector(
                                onTap: _showNotifications,
                                child: Container(
                                  padding: EdgeInsets.all(2.w),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Stack(
                                    children: [
                                      CustomIconWidget(
                                        iconName: 'notifications',
                                        color: Theme.of(context).colorScheme.primary,
                                        size: 5.w,
                                      ),
                                      if (appProvider.unreadNotificationsCount > 0)
                                        Positioned(
                                          right: 0,
                                          top: 0,
                                          child: Container(
                                            padding: EdgeInsets.all(1.w),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).colorScheme.error,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            constraints: BoxConstraints(
                                              minWidth: 4.w,
                                              minHeight: 4.w,
                                            ),
                                            child: Text(
                                              '${appProvider.unreadNotificationsCount}',
                                              style: Theme.of(context)
                                                  .textTheme.labelSmall
                                                  ?.copyWith(
                                                color: Theme.of(context).colorScheme.onPrimary,
                                                fontSize: 8.sp,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(width: 3.w),
                          GestureDetector(
                            onTap: _navigateToProfile,
                            child: Container(
                              width: 12.w,
                              height: 12.w,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: CustomImageWidget(
                                  imageUrl: 'https://img.rocket.new/generatedImages/rocket_gen_img_1b13c24a7-1762249012963.png',
                                  width: 12.w,
                                  height: 12.w,
                                  fit: BoxFit.cover,
                                  semanticLabel: 'User avatar',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Offline status indicator
                Consumer<AppProvider>(
                  builder: (context, appProvider, child) {
                    // For mock implementation, we'll always show as online
                    // if (!appProvider.isOnline) {
                    //   return Container(
                    //     width: double.infinity,
                    //     padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    //     margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    //     decoration: BoxDecoration(
                    //       color: AppTheme.errorLight.withValues(alpha: 0.1),
                    //       borderRadius: BorderRadius.circular(8),
                    //       border: Border.all(
                    //         color: AppTheme.errorLight,
                    //       ),
                    //     ),
                    //     child: Row(
                    //       children: [
                    //         Icon(
                    //           Icons.cloud_off,
                    //           color: AppTheme.errorLight,
                    //           size: 4.w,
                    //         ),
                    //         SizedBox(width: 2.w),
                    //         Text(
                    //           'Offline mode - Data will sync when online',
                    //           style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    //             color: AppTheme.errorLight,
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   );
                    // }
                    return SizedBox.shrink();
                  },
                ),

                // Balance Card
                BalanceDisplayWidget(),

                // Usage Overview
                UsageChartWidget(),

                // Action Buttons
                QuickActionsWidget(),

                // Recent Transactions
                RecentTransactionsWidget(
                  onViewAll: _navigateToHistory,
                ),

                SizedBox(height: 10.h), // Bottom padding for FAB
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNoHouseholdContent() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.home,
              size: 20.w,
              color: Theme.of(context).colorScheme.primary,
            ),
            SizedBox(height: 2.h),
            Text(
              'Household Setup Required',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Please set up your household details to start using the app',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            SizedBox(
              width: 60.w,
              height: 6.h,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/household-setup');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Setup Household',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: _buildHomeContent(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flash_on),
            label: 'Recharge',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Bills',
          ),
        ],
        currentIndex: _currentIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        onTap: (index) {
          if (index == 0) {
            // Home - do nothing, already on home
          } else if (index == 1) {
            _navigateToRecharge();
          } else if (index == 2) {
            _navigateToHistory();
          } else if (index == 3) {
            Navigator.pushNamed(context, '/bills-screen');
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToRecharge,
        backgroundColor: Theme.of(context).colorScheme.secondary,
        child: Icon(
          Icons.add,
          color: Theme.of(context).colorScheme.onSecondary,
          size: 6.w,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
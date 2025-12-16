import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';

class AccountInfoWidget extends StatelessWidget {
  const AccountInfoWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        final user = appProvider.currentUser;
        final household = appProvider.currentHousehold;
        
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildInfoItem(
                context,
                icon: Icons.person,
                title: 'Full Name',
                value: user?.name ?? 'N/A',
              ),
              _buildDivider(),
              _buildInfoItem(
                context,
                icon: Icons.email,
                title: 'Email Address',
                value: user?.email ?? 'N/A',
              ),
              _buildDivider(),
              _buildInfoItem(
                context,
                icon: Icons.phone,
                title: 'Phone Number',
                value: user?.phoneNumber ?? 'N/A',
              ),
              _buildDivider(),
              _buildInfoItem(
                context,
                icon: Icons.home,
                title: 'Flat Number',
                value: household?.flatNumber ?? 'N/A',
              ),
              _buildDivider(),
              _buildInfoItem(
                context,
                icon: Icons.flash_on,
                title: 'Meter Number',
                value: household?.meterNumber ?? 'N/A',
              ),
              _buildDivider(),
              _buildInfoItem(
                context,
                icon: Icons.account_balance,
                title: 'CA Number',
                value: household?.caNumber ?? 'N/A',
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildInfoItem(BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: Theme.of(context).primaryColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        ),
      ),
      subtitle: Text(
        value,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.grey[800],
        ),
      ),
    );
  }
  
  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 72,
      color: Colors.grey[300],
    );
  }
}
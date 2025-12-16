import 'package:flutter/material.dart';
import '../services/auth_service_mock.dart';

class ProfileScreen extends StatefulWidget {
  final AuthServiceMock authService;
  final VoidCallback onLogout;

  ProfileScreen({required this.authService, required this.onLogout});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final user = widget.authService.currentUser;
    final household = widget.authService.currentHousehold;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile header
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  SizedBox(height: 15),
                  Text(
                    user?.name ?? 'User',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            // Account information
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Account Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 15),
            if (household != null) ...[
              Card(
                margin: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildProfileItem('CA Number', household.caNumber, Icons.account_balance),
                    Divider(height: 1),
                    _buildProfileItem('Meter Number', household.meterNumber, Icons.flash_on),
                    Divider(height: 1),
                    _buildProfileItem('Flat Number', household.flatNumber, Icons.apartment),
                    Divider(height: 1),
                    _buildProfileItem('Building ID', household.buildingId, Icons.business),
                    Divider(height: 1),
                    _buildProfileItem('Tariff Type', household.tariffType, Icons.category),
                  ],
                ),
              ),
              SizedBox(height: 20),
              // Balance information
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Balance Information',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 15),
              Card(
                margin: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildProfileItem('Current Balance', '₹${household.currentBalance.toStringAsFixed(2)}', Icons.account_balance_wallet),
                    Divider(height: 1),
                    _buildProfileItem('Available Units', '${household.currentUnits.toStringAsFixed(2)} kWh', Icons.flash_on),
                  ],
                ),
              ),
            ],
            SizedBox(height: 30),
            // Action buttons
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Implement edit household
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Edit household functionality would be implemented here')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                  child: Text(
                    'Edit Household Details',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 15),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/settings');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[300],
                  ),
                  child: Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 15),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // Show confirmation dialog
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: Text('Logout'),
                          content: Text('Are you sure you want to logout?'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                widget.onLogout();
                              },
                              child: Text('Logout'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(String label, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(
        label,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 16,
        ),
      ),
      trailing: Text(
        value,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
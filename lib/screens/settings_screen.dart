import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 20),
            // Account settings
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Account',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 10),
            Card(
              margin: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildSettingsItem(
                    'Edit Profile',
                    Icons.person,
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Edit profile functionality would be implemented here')),
                      );
                    },
                  ),
                  Divider(height: 1),
                  _buildSettingsItem(
                    'Change Password',
                    Icons.lock,
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Change password functionality would be implemented here')),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            // Preferences
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Preferences',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 10),
            Card(
              margin: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildSwitchSettingsItem(
                    'Notifications',
                    Icons.notifications,
                    _notificationsEnabled,
                    (value) {
                      setState(() {
                        _notificationsEnabled = value;
                      });
                    },
                  ),
                  Divider(height: 1),
                  _buildSwitchSettingsItem(
                    'Dark Mode',
                    Icons.dark_mode,
                    _darkModeEnabled,
                    (value) {
                      setState(() {
                        _darkModeEnabled = value;
                      });
                    },
                  ),
                  Divider(height: 1),
                  _buildDropdownSettingsItem(
                    'Language',
                    Icons.language,
                    _selectedLanguage,
                    ['English', 'Hindi', 'Kannada'],
                    (value) {
                      if (value != null) {
                        setState(() {
                          _selectedLanguage = value;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            // Support
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Support',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 10),
            Card(
              margin: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildSettingsItem(
                    'Help & Support',
                    Icons.help,
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Help & support functionality would be implemented here')),
                      );
                    },
                  ),
                  Divider(height: 1),
                  _buildSettingsItem(
                    'FAQ',
                    Icons.question_answer,
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('FAQ functionality would be implemented here')),
                      );
                    },
                  ),
                  Divider(height: 1),
                  _buildSettingsItem(
                    'Contact Us',
                    Icons.contact_mail,
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Contact us functionality would be implemented here')),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            // About
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'About',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 10),
            Card(
              margin: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildSettingsItem(
                    'Privacy Policy',
                    Icons.privacy_tip,
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Privacy policy functionality would be implemented here')),
                      );
                    },
                  ),
                  Divider(height: 1),
                  _buildSettingsItem(
                    'Terms of Service',
                    Icons.description,
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Terms of service functionality would be implemented here')),
                      );
                    },
                  ),
                  Divider(height: 1),
                  _buildSettingsItem(
                    'About P3',
                    Icons.info,
                    () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('About P3 - Pre Power Pay'),
                            content: Text(
                              'P3 - Pre Power Pay is a prepaid electricity payment application designed for BESCOM consumers. '
                              'This application allows users to recharge their electricity accounts, view transaction history, '
                              'and monitor their electricity usage.\n\n'
                              'Version: 1.0.0\n'
                              'Developed by: Pre Power Pay Team',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: Text('OK'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildSwitchSettingsItem(String title, IconData icon, bool value, Function(bool) onChanged) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.blue,
      ),
    );
  }

  Widget _buildDropdownSettingsItem(
    String title, 
    IconData icon, 
    String value, 
    List<String> items, 
    Function(String?) onChanged
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      trailing: DropdownButton<String>(
        value: value,
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}
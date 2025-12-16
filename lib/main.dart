import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/recharge_screen.dart';
import 'screens/history_screen.dart';
import 'screens/bills_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tariff_categories_screen.dart';
import 'services/auth_service_mock.dart';
import 'services/user_manager.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AuthServiceMock _authService = AuthServiceMock();
  bool _isLoggedIn = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      // Use the optimized UserManager to check login status
      bool isLoggedIn = await UserManager.checkLoginStatus();
      
      // Only update state if needed to avoid unnecessary rebuilds
      if (mounted) {
        setState(() {
          _isLoggedIn = isLoggedIn;
          _isLoading = false;
        });
      }
    } catch (e) {
      // If there's an error, assume not logged in and continue
      if (mounted) {
        setState(() {
          _isLoggedIn = false;
          _isLoading = false;
        });
      }
    }
  }

  void _login() {
    if (mounted) {
      setState(() {
        _isLoggedIn = true;
      });
    }
    UserManager.setLoggedIn(true);
  }

  void _logout() {
    _authService.signOut();
    if (mounted) {
      setState(() {
        _isLoggedIn = false;
      });
    }
    UserManager.logout();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text('Loading...'),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'P3 - Pre Power Pay',
      theme: AppTheme.light,
      // Use a Navigator widget to provide navigation context
      home: Builder(
        builder: (BuildContext context) {
          return _isLoggedIn 
            ? HomeScreen(authService: _authService, onLogout: _logout) 
            : SplashScreen(onNavigate: (screen) {
                if (screen == 'login') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LoginScreen(authService: _authService, onLogin: _login),
                    ),
                  );
                } else if (screen == 'home') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomeScreen(authService: _authService, onLogout: _logout),
                    ),
                  );
                }
              });
        },
      ),
      routes: {
        '/splash': (context) => Builder(
          builder: (BuildContext context) {
            return SplashScreen(onNavigate: (screen) {
              if (screen == 'login') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(authService: _authService, onLogin: _login),
                  ),
                );
              } else if (screen == 'home') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomeScreen(authService: _authService, onLogout: _logout),
                  ),
                );
              }
            });
          },
        ),
        '/login': (context) => LoginScreen(authService: _authService, onLogin: _login),
        '/register': (context) => RegisterScreen(authService: _authService, onLogin: _login),
        '/home': (context) => HomeScreen(authService: _authService, onLogout: _logout),
        '/recharge': (context) => RechargeScreen(authService: _authService),
        '/history': (context) => HistoryScreen(authService: _authService),
        '/bills': (context) => BillsScreen(authService: _authService),
        '/analytics': (context) => AnalyticsScreen(authService: _authService),
        '/profile': (context) => ProfileScreen(authService: _authService, onLogout: _logout),
        '/settings': (context) => SettingsScreen(),
        '/tariff': (context) => TariffCategoriesScreen(),
      },
    );
  }
}
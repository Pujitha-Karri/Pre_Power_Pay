import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
import 'services/auth_service_mock.dart';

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
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    
    setState(() {
      _isLoggedIn = isLoggedIn;
      _isLoading = false;
    });
  }

  void _login() {
    setState(() {
      _isLoggedIn = true;
    });
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool('isLoggedIn', true);
    });
  }

  void _logout() {
    _authService.signOut();
    setState(() {
      _isLoggedIn = false;
    });
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool('isLoggedIn', false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'P3 - Pre Power Pay',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashScreen(),
      routes: {
        '/splash': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(
          authService: _authService,
          onLogin: _login,
        ),
        '/register': (context) => RegisterScreen(
          authService: _authService,
          onLogin: _login,
        ),
        '/home': (context) => HomeScreen(authService: _authService, onLogout: _logout),
        '/recharge': (context) => RechargeScreen(authService: _authService),
        '/history': (context) => HistoryScreen(authService: _authService),
        '/bills': (context) => BillsScreen(authService: _authService),
        '/analytics': (context) => AnalyticsScreen(authService: _authService),
        '/profile': (context) => ProfileScreen(authService: _authService, onLogout: _logout),
        '/settings': (context) => SettingsScreen(),
      },
    );
  }
}
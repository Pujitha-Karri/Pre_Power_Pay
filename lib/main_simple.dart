import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service_mock.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(SimpleApp());
}

class SimpleApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'P3 - Pre Power Pay',
      theme: AppTheme.light,
      // darkTheme: AppTheme.dark, // Comment out dark theme for now
      themeMode: ThemeMode.light,
      home: SplashScreen(),
      routes: {
        '/splash': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(
              authService: AuthServiceMock(),
              onLogin: () {},
            ),
        '/home': (context) => HomeScreen(
              authService: AuthServiceMock(),
              onLogout: () {},
            ),
      },
    );
  }
}
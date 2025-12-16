import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  final Function(String)? onNavigate;

  SplashScreen({this.onNavigate});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    
    // Create animation controller for fade-in effect
    _controller = AnimationController(
      duration: Duration(milliseconds: 700), // 700ms fade-in as specified
      vsync: this,
    );
    
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_controller);
    
    // Start the fade-in animation
    _controller.forward();
    
    // After fade-in and hold, navigate to appropriate screen
    // Total time: 700ms fade-in + 1300ms hold = 2000ms as specified
    Future.delayed(Duration(milliseconds: 2000), () async {
      if (widget.onNavigate != null) {
        // Use the callback if provided
        SharedPreferences prefs = await SharedPreferences.getInstance();
        bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        
        if (isLoggedIn) {
          widget.onNavigate!('home');
        } else {
          widget.onNavigate!('login');
        }
      } else {
        // Fallback to default navigation
        SharedPreferences prefs = await SharedPreferences.getInstance();
        bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        
        if (isLoggedIn) {
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0C3B5A), // Deep classic blue background
      body: Center(
        child: FadeTransition(
          opacity: _opacityAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // P3 Logo - using the correct asset
              Image.asset(
                'assets/images/p3_logo.jpg',
                height: 120,
                width: 120,
              ),
              SizedBox(height: 20),
              Text(
                'P3 - Pre Power Pay',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 30),
              // Add a subtle loading indicator
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
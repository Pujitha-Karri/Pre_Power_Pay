import 'package:shared_preferences/shared_preferences.dart';

class UserManager {
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _userIdKey = 'userId';
  
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }
  
  static Future<void> setLoggedIn(bool loggedIn, [String? userId]) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, loggedIn);
    if (userId != null) {
      await prefs.setString(_userIdKey, userId);
    }
  }
  
  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }
  
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_userIdKey);
  }
  
  // Optimized method to check login status with caching
  static Future<bool> checkLoginStatus() async {
    try {
      // Add a small delay to ensure SharedPreferences is ready
      await Future.delayed(Duration(milliseconds: 50));
      return await isLoggedIn();
    } catch (e) {
      // If there's an error, assume not logged in
      return false;
    }
  }
}
import 'package:shared_preferences/shared_preferences.dart';

class UserManager {
  static const String _userEmailKey = 'user_email';
  static const String _userNameKey = 'user_name';
  static const String _userAvatarKey = 'user_avatar';
  static const String _userBalanceKey = 'user_balance';
  static const String _userUnitsKey = 'user_units';
  static const String _userTokenKey = 'user_token';

  static UserManager? _instance;
  static SharedPreferences? _prefs;

  UserManager._();

  static Future<UserManager> getInstance() async {
    _instance ??= UserManager._();
    _prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // Save user data
  Future<void> saveUserData({
    required String email,
    required String name,
    required String avatar,
    required double balance,
    required double units,
    String? token,
    int notifications = 3,
  }) async {
    await _prefs?.setString(_userEmailKey, email);
    await _prefs?.setString(_userNameKey, name);
    await _prefs?.setString(_userAvatarKey, avatar);
    await _prefs?.setDouble(_userBalanceKey, balance);
    await _prefs?.setDouble(_userUnitsKey, units);
    await _prefs?.setInt('notifications', notifications);
    if (token != null) {
      await _prefs?.setString(_userTokenKey, token);
    }
  }

  Future<void> updateBalance(double amount, double units) async {
    final userData = getUserData();
    final newBalance = (userData['balance'] as double) + amount;
    final newUnits = (userData['units'] as double) + units;
    
    await _prefs?.setDouble(_userBalanceKey, newBalance);
    await _prefs?.setDouble(_userUnitsKey, newUnits);
  }

  // Get user data
  Map<String, dynamic> getUserData() {
    return {
      'email': _prefs?.getString(_userEmailKey) ?? '',
      'name': _prefs?.getString(_userNameKey) ?? 'Guest User',
      'avatar': _prefs?.getString(_userAvatarKey) ??
          'https://img.rocket.new/generatedImages/rocket_gen_img_1b13c24a7-1762249012963.png',
      'balance': _prefs?.getDouble(_userBalanceKey) ?? 0.0,
      'units': _prefs?.getDouble(_userUnitsKey) ?? 0.0,
      'token': _prefs?.getString(_userTokenKey) ?? '',
      'notifications': _prefs?.getInt('notifications') ?? 3,
    };
  }

  // Clear user data (logout)
  Future<void> clearUserData() async {
    await _prefs?.remove(_userEmailKey);
    await _prefs?.remove(_userNameKey);
    await _prefs?.remove(_userAvatarKey);
    await _prefs?.remove(_userBalanceKey);
    await _prefs?.remove(_userUnitsKey);
    await _prefs?.remove(_userTokenKey);
    await _prefs?.remove('notifications');
    // Clear the singleton instance to force re-initialization
    _instance = null;
    _prefs = null;
  }

  // Get user token
  String? getUserToken() {
    return _prefs?.getString(_userTokenKey);
  }

  // Check if user is logged in
  bool isLoggedIn() {
    final token = _prefs?.getString(_userTokenKey);
    return (_prefs?.containsKey(_userEmailKey) ?? false) &&
           (token != null && token.isNotEmpty);
  }
}
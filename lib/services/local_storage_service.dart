import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _userKey = 'user_data';
  static const String _householdKey = 'household_data';
  static const String _settingsKey = 'app_settings';
  static const String _lastSyncKey = 'last_sync_time';
  static const String _offlineTransactionsKey = 'offline_transactions';
  
  late SharedPreferences _prefs;

  Future<LocalStorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // Save user data
  Future<bool> saveUserData(Map<String, dynamic> userData) async {
    String userDataString = jsonEncode(userData);
    return await _prefs.setString(_userKey, userDataString);
  }

  // Get user data
  Map<String, dynamic>? getUserData() {
    String? userDataString = _prefs.getString(_userKey);
    if (userDataString != null) {
      return jsonDecode(userDataString);
    }
    return null;
  }

  // Save household data
  Future<bool> saveHouseholdData(Map<String, dynamic> householdData) async {
    String householdDataString = jsonEncode(householdData);
    return await _prefs.setString(_householdKey, householdDataString);
  }

  // Get household data
  Map<String, dynamic>? getHouseholdData() {
    String? householdDataString = _prefs.getString(_householdKey);
    if (householdDataString != null) {
      return jsonDecode(householdDataString);
    }
    return null;
  }

  // Save app settings
  Future<bool> saveSettings(Map<String, dynamic> settings) async {
    String settingsString = jsonEncode(settings);
    return await _prefs.setString(_settingsKey, settingsString);
  }

  // Get app settings
  Map<String, dynamic>? getSettings() {
    String? settingsString = _prefs.getString(_settingsKey);
    if (settingsString != null) {
      return jsonDecode(settingsString);
    }
    return null;
  }

  // Save last sync time
  Future<bool> saveLastSyncTime(DateTime syncTime) async {
    return await _prefs.setInt(_lastSyncKey, syncTime.millisecondsSinceEpoch);
  }

  // Get last sync time
  DateTime? getLastSyncTime() {
    int? syncTimeMillis = _prefs.getInt(_lastSyncKey);
    if (syncTimeMillis != null) {
      return DateTime.fromMillisecondsSinceEpoch(syncTimeMillis);
    }
    return null;
  }

  // Save offline transactions
  Future<bool> saveOfflineTransactions(List<Map<String, dynamic>> transactions) async {
    String transactionsString = jsonEncode(transactions);
    return await _prefs.setString(_offlineTransactionsKey, transactionsString);
  }

  // Get offline transactions
  List<Map<String, dynamic>> getOfflineTransactions() {
    String? transactionsString = _prefs.getString(_offlineTransactionsKey);
    if (transactionsString != null) {
      List<dynamic> transactionsList = jsonDecode(transactionsString);
      return transactionsList.cast<Map<String, dynamic>>();
    }
    return [];
  }

  // Add offline transaction
  Future<bool> addOfflineTransaction(Map<String, dynamic> transaction) async {
    List<Map<String, dynamic>> transactions = getOfflineTransactions();
    transactions.add(transaction);
    return await saveOfflineTransactions(transactions);
  }

  // Clear all data
  Future<bool> clearAllData() async {
    await _prefs.remove(_userKey);
    await _prefs.remove(_householdKey);
    await _prefs.remove(_settingsKey);
    await _prefs.remove(_lastSyncKey);
    await _prefs.remove(_offlineTransactionsKey);
    return true;
  }

  // Check if user is logged in
  bool isLoggedIn() {
    return _prefs.containsKey(_userKey);
  }
}
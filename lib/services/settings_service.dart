import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _notificationsKey = 'notifications_enabled';
  static const String _darkModeKey = 'dark_mode_enabled';
  static const String _languageKey = 'app_language';
  static const String _biometricAuthKey = 'biometric_auth_enabled';
  static const String _autoSyncKey = 'auto_sync_enabled';
  static const String _reminderTimeKey = 'reminder_time';
  
  late SharedPreferences _prefs;

  Future<SettingsService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // Notifications
  bool get notificationsEnabled {
    return _prefs.getBool(_notificationsKey) ?? true;
  }

  Future<bool> setNotificationsEnabled(bool enabled) async {
    return await _prefs.setBool(_notificationsKey, enabled);
  }

  // Dark mode
  bool get darkModeEnabled {
    return _prefs.getBool(_darkModeKey) ?? false;
  }

  Future<bool> setDarkModeEnabled(bool enabled) async {
    return await _prefs.setBool(_darkModeKey, enabled);
  }

  // Language
  String get language {
    return _prefs.getString(_languageKey) ?? 'en';
  }

  Future<bool> setLanguage(String languageCode) async {
    return await _prefs.setString(_languageKey, languageCode);
  }

  // Biometric authentication
  bool get biometricAuthEnabled {
    return _prefs.getBool(_biometricAuthKey) ?? false;
  }

  Future<bool> setBiometricAuthEnabled(bool enabled) async {
    return await _prefs.setBool(_biometricAuthKey, enabled);
  }

  // Auto sync
  bool get autoSyncEnabled {
    return _prefs.getBool(_autoSyncKey) ?? true;
  }

  Future<bool> setAutoSyncEnabled(bool enabled) async {
    return await _prefs.setBool(_autoSyncKey, enabled);
  }

  // Reminder time
  String get reminderTime {
    return _prefs.getString(_reminderTimeKey) ?? '09:00';
  }

  Future<bool> setReminderTime(String time) async {
    return await _prefs.setString(_reminderTimeKey, time);
  }

  // Reset all settings to default
  Future<void> resetToDefaults() async {
    await _prefs.setBool(_notificationsKey, true);
    await _prefs.setBool(_darkModeKey, false);
    await _prefs.setString(_languageKey, 'en');
    await _prefs.setBool(_biometricAuthKey, false);
    await _prefs.setBool(_autoSyncKey, true);
    await _prefs.setString(_reminderTimeKey, '09:00');
  }

  // Get all settings as a map
  Map<String, dynamic> getAllSettings() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'darkModeEnabled': darkModeEnabled,
      'language': language,
      'biometricAuthEnabled': biometricAuthEnabled,
      'autoSyncEnabled': autoSyncEnabled,
      'reminderTime': reminderTime,
    };
  }
}
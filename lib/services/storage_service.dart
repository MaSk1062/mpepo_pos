import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  StorageService(this._prefs) : _secureStorage = const FlutterSecureStorage();

  // Auth token storage
  Future<void> saveAuthToken(String token) async {
    await _secureStorage.write(key: 'auth_token', value: token);
  }

  Future<String?> getAuthToken() async {
    return await _secureStorage.read(key: 'auth_token');
  }

  Future<void> clearAuthToken() async {
    await _secureStorage.delete(key: 'auth_token');
  }

  // User data storage
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _prefs.setString('user_data', jsonEncode(userData));
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final userDataString = _prefs.getString('user_data');
    if (userDataString != null) {
      return jsonDecode(userDataString);
    }
    return null;
  }

  Future<void> clearUserData() async {
    await _prefs.remove('user_data');
  }

  // App settings
  Future<void> saveAppSettings(Map<String, dynamic> settings) async {
    await _prefs.setString('app_settings', jsonEncode(settings));
  }

  Future<Map<String, dynamic>> getAppSettings() async {
    final settingsString = _prefs.getString('app_settings');
    if (settingsString != null) {
      return jsonDecode(settingsString);
    }
    return {};
  }

  // Theme preferences
  Future<void> saveThemeMode(String themeMode) async {
    await _prefs.setString('theme_mode', themeMode);
  }

  Future<String> getThemeMode() async {
    return _prefs.getString('theme_mode') ?? 'system';
  }

  // Last sync time
  Future<void> saveLastSyncTime(DateTime time) async {
    await _prefs.setString('last_sync', time.toIso8601String());
  }

  Future<DateTime?> getLastSyncTime() async {
    final timeString = _prefs.getString('last_sync');
    if (timeString != null) {
      return DateTime.parse(timeString);
    }
    return null;
  }

  // Clear all data
  Future<void> clearAllData() async {
    await _prefs.clear();
    await _secureStorage.deleteAll();
  }
}

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static late SharedPreferences _prefs;
  
  // Keys for different storage items
  static const String _keyToken = 'token';
  static const String _keyUser = 'user';
  static const String _keyLanguage = 'selected_language';
  static const String _keyLanguageCode = 'selected_language_code';
  static const String _keyNotificationsEnabled = 'notifications_enabled';
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyRememberMe = 'remember_me';
  static const String _keyLastLoginEmail = 'last_login_email';
  static const String _keyAppVersion = 'app_version';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ==================== TOKEN METHODS ====================
  
  static Future<void> setToken(String token) async {
    await _prefs.setString(_keyToken, token);
  }

  static String? getToken() {
    return _prefs.getString(_keyToken);
  }

  static Future<void> removeToken() async {
    await _prefs.remove(_keyToken);
  }

  static bool hasToken() {
    return _prefs.containsKey(_keyToken);
  }

  // ==================== USER METHODS ====================
  
  static Future<void> setUser(Map<String, dynamic> user) async {
    await _prefs.setString(_keyUser, json.encode(user));
  }

  static Map<String, dynamic>? getUser() {
    final userString = _prefs.getString(_keyUser);
    if (userString != null) {
      return json.decode(userString);
    }
    return null;
  }

  static Future<void> updateUserField(String field, dynamic value) async {
    final user = getUser();
    if (user != null) {
      user[field] = value;
      await setUser(user);
    }
  }

  static Future<void> removeUser() async {
    await _prefs.remove(_keyUser);
  }

  // ==================== LANGUAGE METHODS ====================
  
  static Future<void> setLanguage(String language, String languageCode) async {
    await _prefs.setString(_keyLanguage, language);
    await _prefs.setString(_keyLanguageCode, languageCode);
  }

  static String getLanguage() {
    return _prefs.getString(_keyLanguage) ?? 'English';
  }

  static String getLanguageCode() {
    return _prefs.getString(_keyLanguageCode) ?? 'en';
  }

  static Future<void> removeLanguage() async {
    await _prefs.remove(_keyLanguage);
    await _prefs.remove(_keyLanguageCode);
  }

  // ==================== NOTIFICATION METHODS ====================
  
  static Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs.setBool(_keyNotificationsEnabled, enabled);
  }

  static bool getNotificationsEnabled() {
    return _prefs.getBool(_keyNotificationsEnabled) ?? true;
  }

  // ==================== ONBOARDING METHODS ====================
  
  static Future<void> setOnboardingCompleted(bool completed) async {
    await _prefs.setBool(_keyOnboardingCompleted, completed);
  }

  static bool isOnboardingCompleted() {
    return _prefs.getBool(_keyOnboardingCompleted) ?? false;
  }

  // ==================== REMEMBER ME METHODS ====================
  
  static Future<void> setRememberMe(bool remember, {String? email}) async {
    await _prefs.setBool(_keyRememberMe, remember);
    if (remember && email != null) {
      await _prefs.setString(_keyLastLoginEmail, email);
    } else if (!remember) {
      await _prefs.remove(_keyLastLoginEmail);
    }
  }

  static bool getRememberMe() {
    return _prefs.getBool(_keyRememberMe) ?? false;
  }

  static String? getLastLoginEmail() {
    return _prefs.getString(_keyLastLoginEmail);
  }

  // ==================== APP VERSION METHODS ====================
  
  static Future<void> setAppVersion(String version) async {
    await _prefs.setString(_keyAppVersion, version);
  }

  static String? getAppVersion() {
    return _prefs.getString(_keyAppVersion);
  }

  static Future<bool> isFirstLaunchAfterUpdate(String currentVersion) async {
    final savedVersion = getAppVersion();
    if (savedVersion == null || savedVersion != currentVersion) {
      await setAppVersion(currentVersion);
      return true;
    }
    return false;
  }

  // ==================== GENERIC METHODS ====================
  
  static Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  static String? getString(String key) {
    return _prefs.getString(key);
  }

  static Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  static bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  static Future<void> setInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  static int? getInt(String key) {
    return _prefs.getInt(key);
  }

  static Future<void> setDouble(String key, double value) async {
    await _prefs.setDouble(key, value);
  }

  static double? getDouble(String key) {
    return _prefs.getDouble(key);
  }

  static Future<void> setStringList(String key, List<String> value) async {
    await _prefs.setStringList(key, value);
  }

  static List<String>? getStringList(String key) {
    return _prefs.getStringList(key);
  }

  static Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  static bool containsKey(String key) {
    return _prefs.containsKey(key);
  }

  // ==================== BULK OPERATIONS ====================
  
  static Future<void> setMultiple(Map<String, dynamic> data) async {
    for (var entry in data.entries) {
      final value = entry.value;
      if (value is String) {
        await _prefs.setString(entry.key, value);
      } else if (value is bool) {
        await _prefs.setBool(entry.key, value);
      } else if (value is int) {
        await _prefs.setInt(entry.key, value);
      } else if (value is double) {
        await _prefs.setDouble(entry.key, value);
      } else if (value is List<String>) {
        await _prefs.setStringList(entry.key, value);
      }
    }
  }

  static Map<String, dynamic> getAll() {
    return _prefs.getKeys().fold({}, (map, key) {
      map[key] = _prefs.get(key);
      return map;
    });
  }

  // ==================== SESSION MANAGEMENT ====================
  
  static Future<void> clearSession() async {
    await removeToken();
    await removeUser();
    await remove(_keyRememberMe);
    await remove(_keyLastLoginEmail);
  }

  static Future<void> clearAll() async {
    await _prefs.clear();
  }

  // ==================== APP SETTINGS ====================
  
  static Future<void> saveAppSettings({
    bool? notifications,
    String? language,
    String? languageCode,
  }) async {
    if (notifications != null) {
      await setNotificationsEnabled(notifications);
    }
    if (language != null && languageCode != null) {
      await setLanguage(language, languageCode);
    }
  }

  static Map<String, dynamic> getAppSettings() {
    return {
      'notifications_enabled': getNotificationsEnabled(),
      'language': getLanguage(),
      'language_code': getLanguageCode(),
    };
  }

  // ==================== DEBUG/UTILITY METHODS ====================
  
  static void printAllKeys() {
    print('=== SharedPreferences Keys ===');
    for (String key in _prefs.getKeys()) {
      print('$key: ${_prefs.get(key)}');
    }
    print('===============================');
  }

  static Future<int> getKeysCount() async {
    return _prefs.getKeys().length;
  }

  static Future<void> removeKeysByPrefix(String prefix) async {
    final keysToRemove = _prefs.getKeys().where((key) => key.startsWith(prefix));
    for (String key in keysToRemove) {
      await _prefs.remove(key);
    }
  }
}
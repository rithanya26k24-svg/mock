import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static const _keyToken = 'ss_auth_token';
  static const _keyUser = 'ss_auth_user';
  static const _keyDemoMode = 'ss_demo_mode';
  static const _keyBaseUrl = 'ss_base_url';
  static const _keyLargeText = 'ss_large_text';
  static const _keyHighContrast = 'ss_high_contrast';
  static const _keyRemindersEnabled = 'ss_reminders_enabled';

  static const String defaultAndroidBaseUrl = 'http://10.0.2.2:3000/api';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String?> getToken() async => (await _prefs).getString(_keyToken);

  Future<void> saveSession({
    required String token,
    required Map<String, dynamic> userJson,
    required bool demoMode,
  }) async {
    final p = await _prefs;
    await p.setString(_keyToken, token);
    await p.setString(_keyUser, jsonEncode(userJson));
    await p.setBool(_keyDemoMode, demoMode);
  }

  Future<Map<String, dynamic>?> getSavedUser() async {
    final raw = (await _prefs).getString(_keyUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<bool> isDemoMode() async => (await _prefs).getBool(_keyDemoMode) ?? false;

  Future<void> clearSession() async {
    final p = await _prefs;
    await p.remove(_keyToken);
    await p.remove(_keyUser);
    await p.remove(_keyDemoMode);
  }

  Future<String> getBaseUrl() async =>
      (await _prefs).getString(_keyBaseUrl) ?? defaultAndroidBaseUrl;

  Future<void> setBaseUrl(String url) async =>
      (await _prefs).setString(_keyBaseUrl, url.trim());

  Future<bool> getLargeText() async =>
      (await _prefs).getBool(_keyLargeText) ?? false;

  Future<void> setLargeText(bool value) async =>
      (await _prefs).setBool(_keyLargeText, value);

  Future<bool> getHighContrast() async =>
      (await _prefs).getBool(_keyHighContrast) ?? false;

  Future<void> setHighContrast(bool value) async =>
      (await _prefs).setBool(_keyHighContrast, value);

  Future<bool> getRemindersEnabled() async =>
      (await _prefs).getBool(_keyRemindersEnabled) ?? true;

  Future<void> setRemindersEnabled(bool value) async =>
      (await _prefs).setBool(_keyRemindersEnabled, value);
}

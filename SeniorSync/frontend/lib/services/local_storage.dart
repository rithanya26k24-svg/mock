import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class LocalStorage {
  static const _keyToken = 'ss_auth_token';
  static const _keyUser = 'ss_auth_user';
  static const _keyDemoMode = 'ss_demo_mode';
  static const _keyBaseUrl = 'ss_base_url';
  static const _keyLargeText = 'ss_large_text';
  static const _keyHighContrast = 'ss_high_contrast';
  static const _keyRemindersEnabled = 'ss_reminders_enabled';
  static const _keyLocalAccounts = 'ss_local_accounts';

  static const String defaultAndroidBaseUrl = ApiConfig.defaultBaseUrl;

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

  // --- Offline local account cache (used only when backend server is unreachable) ---
  Future<List<Map<String, dynamic>>> _getLocalAccounts() async {
    final raw = (await _prefs).getString(_keyLocalAccounts);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> localEmailExists(String email) async {
    final clean = email.trim().toLowerCase();
    final accounts = await _getLocalAccounts();
    return accounts.any(
      (a) => (a['user']?['email']?.toString().toLowerCase() ?? '') == clean,
    );
  }

  /// Lightweight deterministic digest for offline local-only verification.
  /// (Online backend always uses 12-round bcrypt in MongoDB.)
  static String _localDigest(String email, String password) {
    final bytes = utf8.encode('ss_local_v1:${email.toLowerCase()}:$password');
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 = ((h2 << 5) + h2 + b) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }

  Future<void> saveLocalAccount({
    required Map<String, dynamic> userJson,
    required String password,
  }) async {
    final email = userJson['email']?.toString().toLowerCase() ?? '';
    final accounts = await _getLocalAccounts();
    accounts.removeWhere(
      (a) => (a['user']?['email']?.toString().toLowerCase() ?? '') == email,
    );
    accounts.add({
      'user': userJson,
      'verifier': _localDigest(email, password),
    });
    await (await _prefs).setString(_keyLocalAccounts, jsonEncode(accounts));
  }

  Future<Map<String, dynamic>?> verifyLocalAccount(
    String email,
    String password,
  ) async {
    final clean = email.trim().toLowerCase();
    final expected = _localDigest(clean, password);
    final accounts = await _getLocalAccounts();
    for (final a in accounts) {
      final user = a['user'];
      if (user is Map<String, dynamic> &&
          (user['email']?.toString().toLowerCase() ?? '') == clean &&
          a['verifier'] == expected) {
        return user;
      }
    }
    return null;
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

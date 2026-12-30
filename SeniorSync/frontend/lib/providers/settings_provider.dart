import 'package:flutter/foundation.dart';
import '../services/api_client.dart';
import '../services/local_storage.dart';

class SettingsProvider extends ChangeNotifier {
  final LocalStorage _storage;
  final ApiClient apiClient;

  bool _largeText = false;
  bool _highContrast = false;
  bool _remindersEnabled = true;
  bool _serverReachable = false;
  bool _checkingServer = false;
  String _baseUrl = LocalStorage.defaultAndroidBaseUrl;

  SettingsProvider({required this._storage, required this.apiClient});

  bool get largeText => _largeText;
  bool get highContrast => _highContrast;
  bool get remindersEnabled => _remindersEnabled;
  bool get serverReachable => _serverReachable;
  bool get checkingServer => _checkingServer;
  String get baseUrl => _baseUrl;
  double get textScale => _largeText ? 1.18 : 1.0;

  Future<void> load() async {
    _largeText = await _storage.getLargeText();
    _highContrast = await _storage.getHighContrast();
    _remindersEnabled = await _storage.getRemindersEnabled();
    _baseUrl = await _storage.getBaseUrl();
    apiClient.baseUrl = _baseUrl;
    notifyListeners();
  }

  Future<void> setLargeText(bool value) async {
    _largeText = value;
    await _storage.setLargeText(value);
    notifyListeners();
  }

  Future<void> setHighContrast(bool value) async {
    _highContrast = value;
    await _storage.setHighContrast(value);
    notifyListeners();
  }

  Future<void> setRemindersEnabled(bool value) async {
    _remindersEnabled = value;
    await _storage.setRemindersEnabled(value);
    notifyListeners();
  }

  Future<bool> updateBaseUrl(String newUrl) async {
    final trimmed = newUrl.trim();
    if (trimmed.isEmpty) return false;
    _baseUrl = trimmed;
    apiClient.baseUrl = trimmed;
    await _storage.setBaseUrl(trimmed);
    notifyListeners();
    return pingServer();
  }

  Future<bool> pingServer() async {
    _checkingServer = true;
    notifyListeners();
    final ok = await apiClient.checkHealth();
    _serverReachable = ok;
    _checkingServer = false;
    notifyListeners();
    return ok;
  }
}

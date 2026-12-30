import 'package:flutter/foundation.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../services/api_client.dart';
import '../services/local_storage.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient apiClient;
  final LocalStorage _storage;

  UserProfile? _user;
  bool _isDemoMode = false;
  bool _isLoading = false;
  String? _error;

  AuthProvider({required this.apiClient, required this._storage});

  UserProfile? get user => _user;
  bool get isDemoMode => _isDemoMode;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  String? get error => _error;

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  Future<void> restoreSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      final token = await _storage.getToken();
      final userMap = await _storage.getSavedUser();
      final demo = await _storage.isDemoMode();

      if (demo && userMap != null) {
        _isDemoMode = true;
        _user = UserProfile.fromJson(userMap);
      } else if (token != null && token.isNotEmpty && userMap != null) {
        apiClient.token = token;
        _isDemoMode = false;
        _user = UserProfile.fromJson(userMap);
        // Refresh profile silently in background if reachable
        try {
          final res = await apiClient.get('/auth/me');
          if (res['user'] is Map<String, dynamic>) {
            _user = UserProfile.fromJson(res['user'] as Map<String, dynamic>);
            await _storage.saveSession(
              token: token,
              userJson: _user!.toJson(),
              demoMode: false,
            );
          }
        } catch (_) {
          // Keep cached profile if backend is temporarily offline.
        }
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await apiClient.post('/auth/login', {
        'email': email.trim(),
        'password': password,
      });
      final token = res['token']?.toString() ?? '';
      final userJson = res['user'] as Map<String, dynamic>;
      apiClient.token = token;
      _user = UserProfile.fromJson(userJson);
      _isDemoMode = false;
      await _storage.saveSession(
        token: token,
        userJson: userJson,
        demoMode: false,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await apiClient.post('/auth/register', {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'phone': phone.trim(),
      });
      final token = res['token']?.toString() ?? '';
      final userJson = res['user'] as Map<String, dynamic>;
      apiClient.token = token;
      _user = UserProfile.fromJson(userJson);
      _isDemoMode = false;
      await _storage.saveSession(
        token: token,
        userJson: userJson,
        demoMode: false,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> enterDemoMode({bool asAdmin = false}) async {
    _error = null;
    _isDemoMode = true;
    _user = asAdmin ? DemoData.adminProfile : DemoData.seniorProfile;
    apiClient.token = null;
    await _storage.saveSession(
      token: asAdmin ? 'demo-admin' : 'demo',
      userJson: _user!.toJson(),
      demoMode: true,
    );
    notifyListeners();
  }

  Future<String?> updateProfile(Map<String, dynamic> fields) async {
    if (_user == null) return 'Not signed in.';

    if (_isDemoMode) {
      _user = _user!.copyWith(
        name: fields['name'] as String?,
        email: fields['email'] as String?,
        phone: fields['phone'] as String?,
        age: fields['age'] is int
            ? fields['age'] as int
            : int.tryParse(fields['age']?.toString() ?? ''),
        bloodType: fields['bloodType'] as String?,
        address: fields['address'] as String?,
        bio: fields['bio'] as String?,
        emergencyContactName: fields['emergencyContactName'] as String?,
        emergencyContactPhone: fields['emergencyContactPhone'] as String?,
        medicalNotes: fields['medicalNotes'] as String?,
      );
      await _storage.saveSession(
        token: 'demo',
        userJson: _user!.toJson(),
        demoMode: true,
      );
      notifyListeners();
      return null;
    }

    try {
      final res = await apiClient.put('/profile', fields);
      if (res['user'] is Map<String, dynamic>) {
        _user = UserProfile.fromJson(res['user'] as Map<String, dynamic>);
        final token = apiClient.token ?? (await _storage.getToken()) ?? '';
        await _storage.saveSession(
          token: token,
          userJson: _user!.toJson(),
          demoMode: false,
        );
        notifyListeners();
      }
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> logout() async {
    if (!_isDemoMode && apiClient.token != null && apiClient.token!.isNotEmpty) {
      try {
        await apiClient.post('/auth/logout', {});
      } catch (_) {
        // Always clear local session even if server is unreachable.
      }
    }
    _user = null;
    _isDemoMode = false;
    _error = null;
    apiClient.token = null;
    await _storage.clearSession();
    notifyListeners();
  }
}

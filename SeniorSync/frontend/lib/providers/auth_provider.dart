import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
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
  String? _notice;

  AuthProvider({required this.apiClient, required this._storage});

  UserProfile? get user => _user;
  bool get isDemoMode => _isDemoMode;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  String? get error => _error;
  String? get notice => _notice;

  void clearNotice() {
    if (_notice != null) {
      _notice = null;
      notifyListeners();
    }
  }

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
    _notice = null;
    notifyListeners();
    try {
      final res = await apiClient.post(
        '/auth/login',
        {
          'email': email.trim(),
          'password': password,
        },
        const Duration(seconds: 12),
      );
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
      if (e.isNetworkError) {
        final cleanEmail = email.trim().toLowerCase();
        // 1. Check any account created locally while offline.
        final localUser = await _storage.verifyLocalAccount(cleanEmail, password);
        if (localUser != null) {
          _user = UserProfile.fromJson(localUser);
          _isDemoMode = true;
          apiClient.token = null;
          _notice =
              'Server unreachable — signed in to your offline account on this device.';
          await _storage.saveSession(
            token: 'demo-local',
            userJson: localUser,
            demoMode: true,
          );
          _isLoading = false;
          notifyListeners();
          return true;
        }
        // 2. Allow seeded demo accounts to work offline if backend is unreachable.
        if ((cleanEmail == 'user@seniorsync.app' ||
                cleanEmail == 'margaret@seniorsync.app') &&
            password == 'SeniorSync2026!') {
          await enterDemoMode(asAdmin: false);
          _notice = 'Server offline — opened User Demo Mode.';
          _isLoading = false;
          notifyListeners();
          return true;
        }
        if (cleanEmail == 'admin@seniorsync.app' &&
            password == 'AdminSync2026!') {
          await enterDemoMode(asAdmin: true);
          _notice = 'Server offline — opened Admin Demo Mode.';
          _isLoading = false;
          notifyListeners();
          return true;
        }
        // Clear, actionable guidance instead of a raw timeout error.
        _error =
            'Server is offline. Tap Demo User / Demo Admin below, create an offline account, or update the Server URL.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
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
    _notice = null;
    notifyListeners();
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone.trim();

    try {
      final res = await apiClient.post(
        '/auth/register',
        {
          'name': cleanName,
          'email': cleanEmail,
          'password': password,
          'phone': cleanPhone,
        },
        const Duration(seconds: 12),
      );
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
      // Only fall back to local offline registration when the server is unreachable.
      // Server-returned errors (e.g. 409 duplicate email, 400 validation) are surfaced directly.
      if (e.isNetworkError) {
        if (await _storage.localEmailExists(cleanEmail)) {
          _error = 'An account with this email already exists on this device.';
          _isLoading = false;
          notifyListeners();
          return false;
        }
        final localProfile = UserProfile(
          id: const Uuid().v4(),
          name: cleanName,
          email: cleanEmail,
          role: 'user',
          active: true,
          phone: cleanPhone,
          createdAt: DateTime.now(),
        );
        final json = localProfile.toJson();
        await _storage.saveLocalAccount(userJson: json, password: password);
        await _storage.saveSession(
          token: 'demo-local',
          userJson: json,
          demoMode: true,
        );
        apiClient.token = null;
        _user = localProfile;
        _isDemoMode = true;
        _notice =
            'Server unreachable — account created in offline mode on this device.';
        _isLoading = false;
        notifyListeners();
        return true;
      }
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

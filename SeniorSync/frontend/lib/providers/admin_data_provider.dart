import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../services/api_client.dart';

class AdminDataProvider extends ChangeNotifier {
  final ApiClient apiClient;
  final _uuid = const Uuid();

  bool _isLoading = false;
  bool _demoMode = false;
  String? _error;

  AdminOverviewStats _stats = const AdminOverviewStats();
  List<UserProfile> _users = [];
  List<UserProfile> _recentRegistrations = [];
  List<CommunityEvent> _events = [];
  List<SafetyAlert> _alerts = [];

  AdminDataProvider({required this.apiClient});

  bool get isLoading => _isLoading;
  bool get demoMode => _demoMode;
  String? get error => _error;
  AdminOverviewStats get stats => _stats;
  List<UserProfile> get users => List.unmodifiable(_users);
  List<UserProfile> get recentRegistrations =>
      List.unmodifiable(_recentRegistrations);
  List<CommunityEvent> get events => List.unmodifiable(_events);
  List<CommunityEvent> get upcomingEvents =>
      _events.where((e) => !e.completed).toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  List<SafetyAlert> get alerts => List.unmodifiable(_alerts);

  void _recomputeDemoStats() {
    final demoAtt = DemoData.attendance;
    final attPresent = demoAtt.where((r) => r.status == 'present').length;
    final attRate =
        demoAtt.isEmpty ? 0 : ((attPresent / demoAtt.length) * 100).round();

    _recentRegistrations = [..._users]
      ..sort((a, b) => (b.createdAt ?? DateTime(2000))
          .compareTo(a.createdAt ?? DateTime(2000)));

    _stats = AdminOverviewStats(
      totalMembers: _users.length,
      totalUsers: _users.length,
      standardUsers: _users.where((u) => !u.isAdmin).length,
      adminUsers: _users.where((u) => u.isAdmin).length,
      totalEvents: _events.length,
      upcomingEventsCount: _events.where((e) => !e.completed).length,
      attendanceTotal: demoAtt.length,
      attendancePresent: attPresent,
      attendanceRate: attRate,
      activeAlerts: _alerts.where((a) => a.status == 'active').length,
      resolvedAlerts: _alerts.where((a) => a.status == 'resolved').length,
      totalMedications: DemoData.medications.length,
      totalVitals: DemoData.vitals.length,
      databaseStatus: 'demo',
    );
  }

  void clear() {
    _demoMode = false;
    _error = null;
    _stats = const AdminOverviewStats();
    _users = [];
    _recentRegistrations = [];
    _events = [];
    _alerts = [];
    notifyListeners();
  }

  Future<void> syncAll({required bool isDemoMode}) async {
    _demoMode = isDemoMode;
    _error = null;

    if (isDemoMode) {
      if (_users.isEmpty) {
        _users = List.of(DemoData.adminUsersList);
        _events = List.of(DemoData.communityEvents);
        _alerts = List.of(DemoData.adminAlerts);
      }
      _recomputeDemoStats();
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        apiClient.get('/admin/overview'),
        apiClient.get('/admin/users'),
        apiClient.get('/admin/events'),
        apiClient.get('/admin/alerts'),
      ]);

      final overview = results[0];
      _stats = AdminOverviewStats.fromJson(overview);

      _recentRegistrations = ((overview['recentRegistrations'] as List?) ?? [])
          .map((e) => UserProfile.fromJson(e as Map<String, dynamic>))
          .toList();

      _users = ((results[1]['users'] as List?) ?? [])
          .map((e) => UserProfile.fromJson(e as Map<String, dynamic>))
          .toList();

      _events = ((results[2]['events'] as List?) ?? [])
          .map((e) => CommunityEvent.fromJson(e as Map<String, dynamic>))
          .toList();

      _alerts = ((results[3]['alerts'] as List?) ?? [])
          .map((e) => SafetyAlert.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> createEvent({
    required String title,
    String description = '',
    required String provider,
    required String specialty,
    required String venue,
    required int capacity,
    String imageUrl = '',
    bool published = true,
    required DateTime dateTime,
  }) async {
    if (_demoMode) {
      _events.add(
        CommunityEvent(
          id: _uuid.v4(),
          title: title,
          description: description,
          provider: provider,
          specialty: specialty,
          venue: venue,
          capacity: capacity,
          imageUrl: imageUrl,
          published: published,
          dateTime: dateTime,
        ),
      );
      _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      _recomputeDemoStats();
      notifyListeners();
      return null;
    }
    try {
      await apiClient.post('/admin/events', {
        'title': title,
        'description': description,
        'provider': provider,
        'specialty': specialty,
        'venue': venue,
        'capacity': capacity,
        'imageUrl': imageUrl,
        'published': published,
        'dateTime': dateTime.toIso8601String(),
      });
      await syncAll(isDemoMode: false);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateEvent(
    String eventId, {
    required String title,
    required String description,
    required String provider,
    required String specialty,
    required String venue,
    required int capacity,
    required String imageUrl,
    required bool published,
    required DateTime dateTime,
  }) async {
    if (_demoMode) {
      final idx = _events.indexWhere((e) => e.id == eventId);
      if (idx == -1) return 'Event not found.';
      _events[idx] = _events[idx].copyWith(
        title: title,
        description: description,
        provider: provider,
        specialty: specialty,
        venue: venue,
        capacity: capacity,
        imageUrl: imageUrl,
        published: published,
        dateTime: dateTime,
      );
      _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      _recomputeDemoStats();
      notifyListeners();
      return null;
    }
    try {
      await apiClient.put('/admin/events/$eventId', {
        'title': title,
        'description': description,
        'provider': provider,
        'specialty': specialty,
        'venue': venue,
        'capacity': capacity,
        'imageUrl': imageUrl,
        'published': published,
        'dateTime': dateTime.toIso8601String(),
      });
      await syncAll(isDemoMode: false);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> toggleEventCompleted(String eventId) async {
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) return 'Event not found';
    final nextVal = !_events[idx].completed;

    if (_demoMode) {
      _events[idx] = _events[idx].copyWith(completed: nextVal);
      _recomputeDemoStats();
      notifyListeners();
      return null;
    }
    try {
      await apiClient.patch('/admin/events/$eventId', {'completed': nextVal});
      await syncAll(isDemoMode: false);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteEvent(String eventId) async {
    if (_demoMode) {
      _events.removeWhere((e) => e.id == eventId);
      _recomputeDemoStats();
      notifyListeners();
      return null;
    }
    try {
      await apiClient.delete('/admin/events/$eventId');
      _events.removeWhere((e) => e.id == eventId);
      await syncAll(isDemoMode: false);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateMemberProfile(
    String userId,
    Map<String, dynamic> fields,
  ) async {
    if (_demoMode) {
      final idx = _users.indexWhere((u) => u.id == userId);
      if (idx == -1) return 'Member not found.';
      _users[idx] = _users[idx].copyWith(
        name: fields['name'] as String?,
        email: fields['email'] as String?,
        role: fields['role'] as String?,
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
      _recomputeDemoStats();
      notifyListeners();
      return null;
    }

    try {
      final res = await apiClient.put('/admin/users/$userId', fields);
      if (res['user'] is Map<String, dynamic>) {
        final updated =
            UserProfile.fromJson(res['user'] as Map<String, dynamic>);
        final idx = _users.indexWhere((u) => u.id == userId);
        if (idx != -1) _users[idx] = updated;
      }
      await syncAll(isDemoMode: false);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateUserRole(String userId, String newRole) async {
    if (_demoMode) {
      final idx = _users.indexWhere((u) => u.id == userId);
      if (idx == -1) return 'User not found';
      _users[idx] = _users[idx].copyWith(role: newRole);
      _recomputeDemoStats();
      notifyListeners();
      return null;
    }
    try {
      final res = await apiClient.patch('/admin/users/$userId/role', {
        'role': newRole,
      });
      if (res['user'] is Map<String, dynamic>) {
        final updated =
            UserProfile.fromJson(res['user'] as Map<String, dynamic>);
        final idx = _users.indexWhere((u) => u.id == userId);
        if (idx != -1) _users[idx] = updated;
      }
      await syncAll(isDemoMode: false);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteUser(String userId) async {
    if (_demoMode) {
      _users.removeWhere((u) => u.id == userId);
      _recomputeDemoStats();
      notifyListeners();
      return null;
    }
    try {
      await apiClient.delete('/admin/users/$userId');
      _users.removeWhere((u) => u.id == userId);
      await syncAll(isDemoMode: false);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> resolveAlert(String alertId) async {
    if (_demoMode) {
      final idx = _alerts.indexWhere((a) => a.id == alertId);
      if (idx != -1) {
        _alerts[idx] = _alerts[idx].copyWith(
          status: 'resolved',
          resolvedAt: DateTime.now(),
        );
      }
      _recomputeDemoStats();
      notifyListeners();
      return null;
    }
    try {
      await apiClient.patch('/admin/alerts/$alertId/resolve', {});
      await syncAll(isDemoMode: false);
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}

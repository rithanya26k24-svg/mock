import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../services/api_client.dart';

class AppDataProvider extends ChangeNotifier {
  final ApiClient apiClient;
  final _uuid = const Uuid();

  bool _demoMode = false;
  bool _isSyncing = false;
  bool _isOfflineFallback = false;
  String? _lastError;

  String? _serverGreeting;
  UserProfile? _seniorProfile;
  List<MedicationItem> _medications = [];
  List<VitalReading> _vitals = [];
  List<AppointmentItem> _appointments = [];
  List<CareContact> _contacts = [];
  List<WellnessCheckin> _checkins = [];
  List<SafetyAlert> _alerts = [];
  List<AnnouncementItem> _announcements = [];
  List<DashboardNotification> _notifications = [];
  List<AttendanceRecord> _attendance = [];
  List<CommunityEvent> _publishedEvents = [];

  AppDataProvider({required this.apiClient});

  bool get demoMode => _demoMode;
  bool get isSyncing => _isSyncing;
  bool get isOfflineFallback => _isOfflineFallback;
  String? get lastError => _lastError;
  String? get serverGreeting => _serverGreeting;

  UserProfile? get seniorProfile => _seniorProfile;
  List<MedicationItem> get medications => List.unmodifiable(_medications);
  List<VitalReading> get vitals => List.unmodifiable(_vitals);
  List<AppointmentItem> get appointments => List.unmodifiable(_appointments);
  List<CareContact> get contacts => List.unmodifiable(_contacts);
  List<WellnessCheckin> get checkins => List.unmodifiable(_checkins);
  List<SafetyAlert> get alerts => List.unmodifiable(_alerts);
  List<AnnouncementItem> get announcements => List.unmodifiable(_announcements);
  List<DashboardNotification> get notifications =>
      List.unmodifiable(_notifications);
  List<DashboardNotification> get eventReminders =>
      _notifications.where((n) => n.type == 'event_reminder').toList();
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.read).length;
  List<AttendanceRecord> get attendance => List.unmodifiable(_attendance);
  List<CommunityEvent> get publishedEvents =>
      List.unmodifiable(_publishedEvents);
  int get attendancePresentCount => _attendance
      .where((a) => AttendanceRecord.normalizeStatus(a.status) == 'going')
      .length;
  int get attendanceRate => _attendance.isEmpty
      ? 100
      : ((attendancePresentCount / _attendance.length) * 100).round();

  int get takenMedicationCount => _medications.where((m) => m.takenToday).length;

  MedicationItem? get nextMedication {
    final pending = _medications.where((m) => !m.takenToday).toList();
    if (pending.isNotEmpty) return pending.first;
    return _medications.isNotEmpty ? _medications.first : null;
  }

  AppointmentItem? get nextAppointment {
    final upcoming = _appointments.where((a) => !a.completed).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return upcoming.isNotEmpty ? upcoming.first : null;
  }

  WellnessCheckin? get latestCheckin =>
      _checkins.isNotEmpty ? _checkins.first : null;

  List<SafetyAlert> get activeAlerts =>
      _alerts.where((a) => a.status == 'active').toList();

  VitalReading? latestVital(String type) {
    final matching = _vitals.where((v) => v.type == type).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return matching.isNotEmpty ? matching.first : null;
  }

  List<VitalReading> vitalsForType(String type) {
    final matching = _vitals.where((v) => v.type == type).toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    return matching;
  }

  void loadDemoData({UserProfile? user}) {
    _demoMode = true;
    _isOfflineFallback = false;
    _lastError = null;
    _serverGreeting = null;
    _seniorProfile = user ?? DemoData.seniorProfile;
    _medications = List.of(DemoData.medications);
    _vitals = List.of(DemoData.vitals);
    _appointments = List.of(DemoData.appointments);
    _contacts = List.of(DemoData.contacts);
    _checkins = List.of(DemoData.checkins);
    _announcements = List.of(DemoData.announcements);
    _notifications = List.of(DemoData.notifications);
    _attendance = List.of(DemoData.attendance);
    _publishedEvents = List.of(DemoData.communityEvents);
    _alerts = [];
    notifyListeners();
  }

  void clear() {
    _demoMode = false;
    _isOfflineFallback = false;
    _lastError = null;
    _serverGreeting = null;
    _seniorProfile = null;
    _medications = [];
    _vitals = [];
    _appointments = [];
    _contacts = [];
    _checkins = [];
    _announcements = [];
    _notifications = [];
    _attendance = [];
    _publishedEvents = [];
    _alerts = [];
    notifyListeners();
  }

  Future<void> syncAll({required bool isDemoMode, UserProfile? fallbackUser}) async {
    _demoMode = isDemoMode;
    if (isDemoMode) {
      if (_medications.isEmpty) {
        loadDemoData(user: fallbackUser);
      } else if (fallbackUser != null) {
        _seniorProfile = fallbackUser;
        notifyListeners();
      }
      return;
    }

    _isSyncing = true;
    _lastError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        apiClient.get('/dashboard'),
        apiClient.get('/medications'),
        apiClient.get('/vitals'),
        apiClient.get('/appointments'),
        apiClient.get('/contacts'),
        apiClient.get('/checkins'),
        apiClient.get('/alerts'),
        apiClient.get('/announcements'),
        apiClient.get('/notifications'),
        apiClient.get('/attendance'),
        apiClient.get('/events'),
      ]);

      final dash = results[0];
      _serverGreeting = dash['greeting']?.toString();
      if (dash['senior'] is Map<String, dynamic>) {
        _seniorProfile =
            UserProfile.fromJson(dash['senior'] as Map<String, dynamic>);
      } else {
        _seniorProfile = fallbackUser;
      }

      _medications = ((results[1]['medications'] as List?) ?? [])
          .map((e) => MedicationItem.fromJson(e as Map<String, dynamic>))
          .toList();

      _vitals = ((results[2]['vitals'] as List?) ?? [])
          .map((e) => VitalReading.fromJson(e as Map<String, dynamic>))
          .toList();

      _appointments = ((results[3]['appointments'] as List?) ?? [])
          .map((e) => AppointmentItem.fromJson(e as Map<String, dynamic>))
          .toList();

      _contacts = ((results[4]['contacts'] as List?) ?? [])
          .map((e) => CareContact.fromJson(e as Map<String, dynamic>))
          .toList();

      _checkins = ((results[5]['checkins'] as List?) ?? [])
          .map((e) => WellnessCheckin.fromJson(e as Map<String, dynamic>))
          .toList();

      _alerts = ((results[6]['alerts'] as List?) ?? [])
          .map((e) => SafetyAlert.fromJson(e as Map<String, dynamic>))
          .toList();

      _announcements = ((results[7]['announcements'] as List?) ?? [])
          .map((e) => AnnouncementItem.fromJson(e as Map<String, dynamic>))
          .toList();

      _notifications = ((results[8]['notifications'] as List?) ?? [])
          .map((e) => DashboardNotification.fromJson(e as Map<String, dynamic>))
          .toList();

      _attendance = ((results[9]['records'] as List?) ?? [])
          .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
          .toList();

      _publishedEvents = ((results[10]['events'] as List?) ?? [])
          .map((e) => CommunityEvent.fromJson(e as Map<String, dynamic>))
          .toList();

      _isOfflineFallback = false;
    } catch (e) {
      _lastError = e.toString();
      _isOfflineFallback = true;
      // Seed readable local data if nothing loaded yet.
      if (_medications.isEmpty && _vitals.isEmpty) {
        _seniorProfile = fallbackUser ?? DemoData.seniorProfile;
        _medications = List.of(DemoData.medications);
        _vitals = List.of(DemoData.vitals);
        _appointments = List.of(DemoData.appointments);
        _contacts = List.of(DemoData.contacts);
        _checkins = List.of(DemoData.checkins);
        _announcements = List.of(DemoData.announcements);
        _notifications = List.of(DemoData.notifications);
        _attendance = List.of(DemoData.attendance);
        _publishedEvents = List.of(DemoData.communityEvents);
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // --- Notifications & Event Reminders ---
  Future<void> markNotificationRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1 || _notifications[idx].read) return;
    _notifications[idx] = _notifications[idx].copyWith(read: true);
    notifyListeners();
    if (_demoMode || _isOfflineFallback) return;
    try {
      await apiClient.patch('/notifications/$id/read', {});
    } catch (_) {
      // Keep optimistic UI state cleanly.
    }
  }

  Future<void> markAllNotificationsRead() async {
    _notifications = _notifications.map((n) => n.copyWith(read: true)).toList();
    notifyListeners();
    if (_demoMode || _isOfflineFallback) return;
    try {
      await apiClient.post('/notifications/read-all', {});
    } catch (_) {}
  }

  // --- Event Search, Details & RSVP ---
  Future<List<CommunityEvent>> searchEvents({
    String query = '',
    String filter = 'all',
  }) async {
    if (_demoMode || _isOfflineFallback) {
      final q = query.trim().toLowerCase();
      final now = DateTime.now();
      return _publishedEvents.where((e) {
        final matchesQ = q.isEmpty ||
            e.title.toLowerCase().contains(q) ||
            e.description.toLowerCase().contains(q) ||
            e.venue.toLowerCase().contains(q);
        if (!matchesQ) return false;
        if (filter == 'upcoming') return !e.completed && e.dateTime.isAfter(now);
        if (filter == 'available') return !e.completed && e.availableSpots > 0;
        if (filter == 'past') return e.completed || e.dateTime.isBefore(now);
        return true;
      }).toList();
    }
    try {
      final res = await apiClient.get('/events', query: {
        if (query.trim().isNotEmpty) 'q': query.trim(),
        'filter': filter,
      });
      return ((res['events'] as List?) ?? [])
          .map((e) => CommunityEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _publishedEvents;
    }
  }

  Future<CommunityEvent?> fetchEventDetail(String eventId) async {
    final fallback = _publishedEvents.where((e) => e.id == eventId).firstOrNull;
    if (_demoMode || _isOfflineFallback) return fallback;
    try {
      final res = await apiClient.get('/events/$eventId');
      if (res['event'] is Map<String, dynamic>) {
        final fresh =
            CommunityEvent.fromJson(res['event'] as Map<String, dynamic>);
        final idx = _publishedEvents.indexWhere((e) => e.id == eventId);
        if (idx != -1) {
          _publishedEvents[idx] = fresh;
          notifyListeners();
        }
        return fresh;
      }
    } catch (_) {}
    return fallback;
  }

  Future<String?> submitEventRsvp({
    required CommunityEvent event,
    required String status, // 'going' | 'maybe' | 'not_going'
    String note = '',
  }) async {
    final now = DateTime.now();
    final dateKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    if (_demoMode || _isOfflineFallback) {
      final evIdx = _publishedEvents.indexWhere((e) => e.id == event.id);
      if (evIdx != -1) {
        final current = _publishedEvents[evIdx];
        final wasGoing = current.myResponse == 'going';
        final wasMaybe = current.myResponse == 'maybe';
        final wasNo = current.myResponse == 'not_going';
        int going = current.goingCount - (wasGoing ? 1 : 0);
        int maybe = current.maybeCount - (wasMaybe ? 1 : 0);
        int no = current.notGoingCount - (wasNo ? 1 : 0);
        if (status == 'going') going += 1;
        if (status == 'maybe') maybe += 1;
        if (status == 'not_going') no += 1;
        if (going > current.capacity) {
          return 'This event has reached full capacity.';
        }
        _publishedEvents[evIdx] = current.copyWith(
          goingCount: going.clamp(0, current.capacity),
          maybeCount: maybe.clamp(0, 9999),
          notGoingCount: no.clamp(0, 9999),
          availableSpots: (current.capacity - going).clamp(0, current.capacity),
          myResponse: status,
        );
      }

      final attIdx = _attendance.indexWhere((r) => r.eventId == event.id);
      final rec = AttendanceRecord(
        id: attIdx != -1 ? _attendance[attIdx].id : _uuid.v4(),
        eventId: event.id,
        eventTitle: event.title,
        venue: event.venue,
        date: dateKey,
        status: status,
        note: note,
        recordedAt: now,
      );
      if (attIdx != -1) {
        _attendance[attIdx] = rec;
      } else {
        _attendance.insert(0, rec);
      }
      notifyListeners();
      return null;
    }

    try {
      await apiClient.post('/attendance', {
        'eventId': event.id,
        'eventTitle': event.title,
        'venue': event.venue,
        'status': status,
        'note': note,
        'date': dateKey,
      });
      await fetchEventDetail(event.id);
      final attRes = await apiClient.get('/attendance');
      _attendance = ((attRes['records'] as List?) ?? [])
          .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
          .toList();
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // --- Attendance ---
  Future<void> markAttendance({
    String eventTitle = 'Daily Wellness Check-In',
    String status = 'going',
    String note = '',
  }) async {
    final now = DateTime.now();
    final dateKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    if (_demoMode || _isOfflineFallback) {
      final existingIdx = _attendance.indexWhere(
        (r) =>
            r.date == dateKey &&
            r.eventTitle.toLowerCase() == eventTitle.toLowerCase(),
      );
      final rec = AttendanceRecord(
        id: existingIdx != -1 ? _attendance[existingIdx].id : _uuid.v4(),
        eventTitle: eventTitle,
        date: dateKey,
        status: status,
        note: note,
        recordedAt: now,
      );
      if (existingIdx != -1) {
        _attendance[existingIdx] = rec;
      } else {
        _attendance.insert(0, rec);
      }
      notifyListeners();
      return;
    }

    final res = await apiClient.post('/attendance', {
      'eventTitle': eventTitle,
      'status': status,
      'note': note,
      'date': dateKey,
    });
    if (res['record'] is Map<String, dynamic>) {
      final created =
          AttendanceRecord.fromJson(res['record'] as Map<String, dynamic>);
      final existingIdx = _attendance.indexWhere((r) => r.id == created.id);
      if (existingIdx != -1) {
        _attendance[existingIdx] = created;
      } else {
        _attendance.insert(0, created);
      }
      notifyListeners();
    }
  }

  // --- Medications ---
  Future<void> toggleMedication(String id) async {
    final idx = _medications.indexWhere((m) => m.id == id);
    if (idx == -1) return;
    final previous = _medications[idx];
    _medications[idx] = previous.copyWith(takenToday: !previous.takenToday);
    notifyListeners();

    if (_demoMode || _isOfflineFallback) return;
    try {
      final res = await apiClient.post('/medications/$id/toggle', {});
      if (res['medication'] is Map<String, dynamic>) {
        _medications[idx] =
            MedicationItem.fromJson(res['medication'] as Map<String, dynamic>);
        notifyListeners();
      }
    } catch (e) {
      _medications[idx] = previous;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  Future<void> addMedication({
    required String name,
    required String dosage,
    required String timeOfDay,
    required String scheduledTime,
    String instructions = '',
    String colorHex = '#0F766E',
  }) async {
    final local = MedicationItem(
      id: _uuid.v4(),
      name: name,
      dosage: dosage,
      timeOfDay: timeOfDay,
      scheduledTime: scheduledTime,
      instructions: instructions,
      colorHex: colorHex,
      takenToday: false,
    );

    if (_demoMode || _isOfflineFallback) {
      _medications.add(local);
      _medications.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
      notifyListeners();
      return;
    }

    final res = await apiClient.post('/medications', {
      'name': name,
      'dosage': dosage,
      'timeOfDay': timeOfDay,
      'scheduledTime': scheduledTime,
      'instructions': instructions,
      'colorHex': colorHex,
    });
    final created =
        MedicationItem.fromJson(res['medication'] as Map<String, dynamic>);
    _medications.add(created);
    _medications.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
    notifyListeners();
  }

  Future<void> deleteMedication(String id) async {
    final backup = List<MedicationItem>.from(_medications);
    _medications.removeWhere((m) => m.id == id);
    notifyListeners();
    if (_demoMode || _isOfflineFallback) return;
    try {
      await apiClient.delete('/medications/$id');
    } catch (e) {
      _medications = backup;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  // --- Vitals ---
  String _evaluateStatus(String type, double value, double? secondary) {
    if (type == 'heart_rate' && (value < 55 || value > 105)) return 'attention';
    if (type == 'blood_pressure') {
      final dia = secondary ?? 75;
      if (value >= 130 || dia >= 85 || value < 90 || dia < 55) {
        return 'attention';
      }
    }
    if (type == 'blood_glucose' && (value < 70 || value > 160)) {
      return 'attention';
    }
    return 'normal';
  }

  Future<void> addVital({
    required String type,
    required double value,
    double? secondaryValue,
    String notes = '',
  }) async {
    final entry = VitalReading(
      id: _uuid.v4(),
      type: type,
      value: value,
      secondaryValue: secondaryValue,
      unit: VitalReading.defaultUnitForType(type),
      status: _evaluateStatus(type, value, secondaryValue),
      notes: notes,
      recordedAt: DateTime.now(),
    );

    if (_demoMode || _isOfflineFallback) {
      _vitals.insert(0, entry);
      notifyListeners();
      return;
    }

    final res = await apiClient.post('/vitals', {
      'type': type,
      'value': value,
      'secondaryValue': ?secondaryValue,
      'notes': notes,
    });
    final created = VitalReading.fromJson(res['vital'] as Map<String, dynamic>);
    _vitals.insert(0, created);
    notifyListeners();
  }

  Future<void> deleteVital(String id) async {
    final backup = List<VitalReading>.from(_vitals);
    _vitals.removeWhere((v) => v.id == id);
    notifyListeners();
    if (_demoMode || _isOfflineFallback) return;
    try {
      await apiClient.delete('/vitals/$id');
    } catch (e) {
      _vitals = backup;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  // --- Appointments ---
  Future<void> addAppointment({
    required String title,
    required String provider,
    required String specialty,
    required String location,
    required DateTime dateTime,
    String notes = '',
  }) async {
    final entry = AppointmentItem(
      id: _uuid.v4(),
      title: title,
      provider: provider,
      specialty: specialty,
      location: location,
      dateTime: dateTime,
      notes: notes,
    );

    if (_demoMode || _isOfflineFallback) {
      _appointments.add(entry);
      _appointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      notifyListeners();
      return;
    }

    final res = await apiClient.post('/appointments', {
      'title': title,
      'provider': provider,
      'specialty': specialty,
      'location': location,
      'dateTime': dateTime.toIso8601String(),
      'notes': notes,
    });
    final created =
        AppointmentItem.fromJson(res['appointment'] as Map<String, dynamic>);
    _appointments.add(created);
    _appointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> toggleAppointmentCompleted(String id) async {
    final idx = _appointments.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final previous = _appointments[idx];
    _appointments[idx] = previous.copyWith(completed: !previous.completed);
    notifyListeners();
    if (_demoMode || _isOfflineFallback) return;
    try {
      await apiClient.patch('/appointments/$id', {
        'completed': _appointments[idx].completed,
      });
    } catch (e) {
      _appointments[idx] = previous;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteAppointment(String id) async {
    final backup = List<AppointmentItem>.from(_appointments);
    _appointments.removeWhere((a) => a.id == id);
    notifyListeners();
    if (_demoMode || _isOfflineFallback) return;
    try {
      await apiClient.delete('/appointments/$id');
    } catch (e) {
      _appointments = backup;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  // --- Contacts ---
  Future<void> addContact({
    required String name,
    required String relationship,
    required String phone,
    bool isEmergency = true,
  }) async {
    final contact = CareContact(
      id: _uuid.v4(),
      name: name,
      relationship: relationship,
      phone: phone,
      isEmergency: isEmergency,
    );

    if (_demoMode || _isOfflineFallback) {
      _contacts.add(contact);
      notifyListeners();
      return;
    }

    final res = await apiClient.post('/contacts', {
      'name': name,
      'relationship': relationship,
      'phone': phone,
      'isEmergency': isEmergency,
    });
    final created =
        CareContact.fromJson(res['contact'] as Map<String, dynamic>);
    _contacts.add(created);
    notifyListeners();
  }

  Future<void> deleteContact(String id) async {
    final backup = List<CareContact>.from(_contacts);
    _contacts.removeWhere((c) => c.id == id);
    notifyListeners();
    if (_demoMode || _isOfflineFallback) return;
    try {
      await apiClient.delete('/contacts/$id');
    } catch (e) {
      _contacts = backup;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  // --- Daily Check-in & SOS Alerts ---
  Future<WellnessCheckin> submitCheckin(String mood, {String note = ''}) async {
    final now = DateTime.now();
    final local = WellnessCheckin(
      id: _uuid.v4(),
      mood: mood,
      note: note,
      createdAt: now,
    );

    if (_demoMode || _isOfflineFallback) {
      _checkins.insert(0, local);
      if (mood == 'need_help') {
        _alerts.insert(
          0,
          SafetyAlert(
            id: _uuid.v4(),
            type: 'check_in_help',
            message: note.isNotEmpty
                ? note
                : 'Daily check-in requested assistance.',
            status: 'active',
            createdAt: now,
          ),
        );
      }
      notifyListeners();
      return local;
    }

    final res = await apiClient.post('/checkins', {
      'mood': mood,
      'note': note,
    });
    final created =
        WellnessCheckin.fromJson(res['checkin'] as Map<String, dynamic>);
    _checkins.insert(0, created);
    if (res['alert'] is Map<String, dynamic>) {
      _alerts.insert(
        0,
        SafetyAlert.fromJson(res['alert'] as Map<String, dynamic>),
      );
    }
    notifyListeners();
    return created;
  }

  Future<int> triggerSosAlert({String? message}) async {
    final now = DateTime.now();
    final emergencyCount = _contacts.where((c) => c.isEmergency).length;
    final msg = message ?? 'Emergency SOS triggered from SeniorSync app.';

    if (_demoMode || _isOfflineFallback) {
      _alerts.insert(
        0,
        SafetyAlert(
          id: _uuid.v4(),
          type: 'sos',
          message: msg,
          status: 'active',
          createdAt: now,
        ),
      );
      notifyListeners();
      return emergencyCount;
    }

    final res = await apiClient.post('/alerts', {
      'type': 'sos',
      'message': msg,
    });
    final created =
        SafetyAlert.fromJson(res['alert'] as Map<String, dynamic>);
    _alerts.insert(0, created);
    notifyListeners();
    return (res['notifiedCount'] as num?)?.toInt() ?? emergencyCount;
  }

  Future<void> resolveAlert(String id) async {
    final idx = _alerts.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final previous = _alerts[idx];
    _alerts[idx] = previous.copyWith(
      status: 'resolved',
      resolvedAt: DateTime.now(),
    );
    notifyListeners();
    if (_demoMode || _isOfflineFallback) return;
    try {
      await apiClient.patch('/alerts/$id/resolve', {});
    } catch (e) {
      _alerts[idx] = previous;
      _lastError = e.toString();
      notifyListeners();
    }
  }
}

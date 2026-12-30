class UserProfile {
  final String id;
  final String name;
  final String email;
  final String role; // 'user' or 'admin'
  final bool active;
  final int? age;
  final String phone;
  final String bloodType;
  final String address;
  final String bio;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String medicalNotes;
  final DateTime? createdAt;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.active = true,
    this.age,
    this.phone = '',
    this.bloodType = '',
    this.address = '',
    this.bio = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.medicalNotes = '',
    this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Senior User',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'user',
      active: json['active'] != false,
      age: json['age'] is num ? (json['age'] as num).toInt() : null,
      phone: json['phone']?.toString() ?? '',
      bloodType: json['bloodType']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      emergencyContactName: json['emergencyContactName']?.toString() ?? '',
      emergencyContactPhone: json['emergencyContactPhone']?.toString() ?? '',
      medicalNotes: json['medicalNotes']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'active': active,
        'age': age,
        'phone': phone,
        'bloodType': bloodType,
        'address': address,
        'bio': bio,
        'emergencyContactName': emergencyContactName,
        'emergencyContactPhone': emergencyContactPhone,
        'medicalNotes': medicalNotes,
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      };

  UserProfile copyWith({
    String? name,
    String? email,
    String? role,
    bool? active,
    int? age,
    String? phone,
    String? bloodType,
    String? address,
    String? bio,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? medicalNotes,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      active: active ?? this.active,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      bloodType: bloodType ?? this.bloodType,
      address: address ?? this.address,
      bio: bio ?? this.bio,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      createdAt: createdAt,
    );
  }

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : name;
  }
}

class AdminOverviewStats {
  final int totalMembers;
  final int totalUsers;
  final int standardUsers;
  final int adminUsers;
  final int totalEvents;
  final int upcomingEventsCount;
  final int attendanceTotal;
  final int attendancePresent;
  final int attendanceRate;
  final int activeAlerts;
  final int resolvedAlerts;
  final int totalMedications;
  final int totalVitals;
  final String databaseStatus;

  const AdminOverviewStats({
    this.totalMembers = 0,
    this.totalUsers = 0,
    this.standardUsers = 0,
    this.adminUsers = 0,
    this.totalEvents = 0,
    this.upcomingEventsCount = 0,
    this.attendanceTotal = 0,
    this.attendancePresent = 0,
    this.attendanceRate = 0,
    this.activeAlerts = 0,
    this.resolvedAlerts = 0,
    this.totalMedications = 0,
    this.totalVitals = 0,
    this.databaseStatus = 'disconnected',
  });

  factory AdminOverviewStats.fromJson(Map<String, dynamic> json) {
    final stats = (json['stats'] as Map<String, dynamic>?) ?? json;
    final totalUsers = (stats['totalUsers'] as num?)?.toInt() ?? 0;
    return AdminOverviewStats(
      totalMembers: (stats['totalMembers'] as num?)?.toInt() ?? totalUsers,
      totalUsers: totalUsers,
      standardUsers: (stats['standardUsers'] as num?)?.toInt() ?? 0,
      adminUsers: (stats['adminUsers'] as num?)?.toInt() ?? 0,
      totalEvents: (stats['totalEvents'] as num?)?.toInt() ?? 0,
      upcomingEventsCount:
          (stats['upcomingEventsCount'] as num?)?.toInt() ?? 0,
      attendanceTotal: (stats['attendanceTotal'] as num?)?.toInt() ?? 0,
      attendancePresent: (stats['attendancePresent'] as num?)?.toInt() ?? 0,
      attendanceRate: (stats['attendanceRate'] as num?)?.toInt() ?? 0,
      activeAlerts: (stats['activeAlerts'] as num?)?.toInt() ?? 0,
      resolvedAlerts: (stats['resolvedAlerts'] as num?)?.toInt() ?? 0,
      totalMedications: (stats['totalMedications'] as num?)?.toInt() ?? 0,
      totalVitals: (stats['totalVitals'] as num?)?.toInt() ?? 0,
      databaseStatus: json['database']?.toString() ?? 'connected',
    );
  }
}

class AnnouncementItem {
  final String id;
  final String title;
  final String message;
  final String category;
  final String priority; // 'important' | 'info'
  final bool pinned;
  final String author;
  final DateTime createdAt;

  const AnnouncementItem({
    required this.id,
    required this.title,
    required this.message,
    this.category = 'General',
    this.priority = 'info',
    this.pinned = false,
    this.author = 'SeniorSync Team',
    required this.createdAt,
  });

  factory AnnouncementItem.fromJson(Map<String, dynamic> json) {
    return AnnouncementItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      category: json['category']?.toString() ?? 'General',
      priority: json['priority']?.toString() ?? 'info',
      pinned: json['pinned'] == true,
      author: json['author']?.toString() ?? 'SeniorSync Team',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class DashboardNotification {
  final String id;
  final String type; // 'event_reminder' | 'announcement' | 'medication'
  final String title;
  final String message;
  final DateTime scheduledFor;
  final bool read;
  final DateTime createdAt;

  const DashboardNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.scheduledFor,
    this.read = false,
    required this.createdAt,
  });

  factory DashboardNotification.fromJson(Map<String, dynamic> json) {
    final created = DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.now();
    return DashboardNotification(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'event_reminder',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      scheduledFor:
          DateTime.tryParse(json['scheduledFor']?.toString() ?? '') ?? created,
      read: json['read'] == true,
      createdAt: created,
    );
  }

  DashboardNotification copyWith({bool? read}) {
    return DashboardNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      scheduledFor: scheduledFor,
      read: read ?? this.read,
      createdAt: createdAt,
    );
  }
}

class AttendanceRecord {
  final String id;
  final String userId;
  final String userName;
  final String? eventId;
  final String eventTitle;
  final String venue;
  final String date; // YYYY-MM-DD
  final String status; // 'going' | 'maybe' | 'not_going'
  final String note;
  final DateTime recordedAt;

  const AttendanceRecord({
    required this.id,
    this.userId = '',
    this.userName = '',
    this.eventId,
    required this.eventTitle,
    this.venue = '',
    required this.date,
    required this.status,
    this.note = '',
    required this.recordedAt,
  });

  static String normalizeStatus(String raw) {
    if (raw == 'present') return 'going';
    if (raw == 'excused') return 'maybe';
    if (raw == 'absent') return 'not_going';
    return raw;
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      userName: json['userName']?.toString() ?? '',
      eventId: json['eventId']?.toString(),
      eventTitle: json['eventTitle']?.toString() ?? 'Daily Wellness Check-In',
      venue: json['venue']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      status: normalizeStatus(json['status']?.toString() ?? 'going'),
      note: json['note']?.toString() ?? '',
      recordedAt: DateTime.tryParse(json['recordedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class VenueItem {
  final String id;
  final String name;
  final String address;
  final String city;
  final String notes;
  final int capacity;
  final String mapUrl;

  const VenueItem({
    required this.id,
    required this.name,
    required this.address,
    this.city = '',
    this.notes = '',
    this.capacity = 50,
    this.mapUrl = '',
  });

  factory VenueItem.fromJson(Map<String, dynamic> json) {
    return VenueItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 50,
      mapUrl: json['mapUrl']?.toString() ?? '',
    );
  }

  String get fullAddress =>
      [address, city].where((s) => s.trim().isNotEmpty).join(', ');

  String get effectiveMapUrl {
    if (mapUrl.trim().isNotEmpty) return mapUrl.trim();
    final q = [name, address, city].where((s) => s.trim().isNotEmpty).join(', ');
    return 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(q)}';
  }
}

class EventAttendanceReportRow {
  final String eventId;
  final String eventTitle;
  final String venue;
  final int capacity;
  final int going;
  final int maybe;
  final int notGoing;
  final int totalResponses;
  final int availableSpots;

  const EventAttendanceReportRow({
    required this.eventId,
    required this.eventTitle,
    this.venue = '',
    this.capacity = 50,
    this.going = 0,
    this.maybe = 0,
    this.notGoing = 0,
    this.totalResponses = 0,
    this.availableSpots = 50,
  });

  factory EventAttendanceReportRow.fromJson(Map<String, dynamic> json) {
    return EventAttendanceReportRow(
      eventId: json['eventId']?.toString() ?? '',
      eventTitle: json['eventTitle']?.toString() ?? '',
      venue: json['venue']?.toString() ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 50,
      going: (json['going'] as num?)?.toInt() ?? 0,
      maybe: (json['maybe'] as num?)?.toInt() ?? 0,
      notGoing: (json['notGoing'] as num?)?.toInt() ?? 0,
      totalResponses: (json['totalResponses'] as num?)?.toInt() ?? 0,
      availableSpots: (json['availableSpots'] as num?)?.toInt() ?? 0,
    );
  }
}

class MemberAttendanceReportRow {
  final String userId;
  final String name;
  final String email;
  final bool active;
  final int going;
  final int maybe;
  final int notGoing;
  final int totalResponses;
  final int attendanceRate;

  const MemberAttendanceReportRow({
    required this.userId,
    required this.name,
    required this.email,
    this.active = true,
    this.going = 0,
    this.maybe = 0,
    this.notGoing = 0,
    this.totalResponses = 0,
    this.attendanceRate = 0,
  });

  factory MemberAttendanceReportRow.fromJson(Map<String, dynamic> json) {
    return MemberAttendanceReportRow(
      userId: json['userId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      active: json['active'] != false,
      going: (json['going'] as num?)?.toInt() ?? 0,
      maybe: (json['maybe'] as num?)?.toInt() ?? 0,
      notGoing: (json['notGoing'] as num?)?.toInt() ?? 0,
      totalResponses: (json['totalResponses'] as num?)?.toInt() ?? 0,
      attendanceRate: (json['attendanceRate'] as num?)?.toInt() ?? 0,
    );
  }
}

class MedicationItem {
  final String id;
  final String name;
  final String dosage;
  final String timeOfDay; // Morning, Afternoon, Evening, Bedtime
  final String scheduledTime; // HH:mm
  final String instructions;
  final String colorHex;
  final bool takenToday;

  const MedicationItem({
    required this.id,
    required this.name,
    required this.dosage,
    required this.timeOfDay,
    required this.scheduledTime,
    this.instructions = '',
    this.colorHex = '#0F766E',
    this.takenToday = false,
  });

  factory MedicationItem.fromJson(Map<String, dynamic> json) {
    return MedicationItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      dosage: json['dosage']?.toString() ?? '',
      timeOfDay: json['timeOfDay']?.toString() ?? 'Morning',
      scheduledTime: json['scheduledTime']?.toString() ?? '08:00',
      instructions: json['instructions']?.toString() ?? '',
      colorHex: json['colorHex']?.toString() ?? '#0F766E',
      takenToday: json['takenToday'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dosage': dosage,
        'timeOfDay': timeOfDay,
        'scheduledTime': scheduledTime,
        'instructions': instructions,
        'colorHex': colorHex,
        'takenToday': takenToday,
      };

  MedicationItem copyWith({
    String? name,
    String? dosage,
    String? timeOfDay,
    String? scheduledTime,
    String? instructions,
    String? colorHex,
    bool? takenToday,
  }) {
    return MedicationItem(
      id: id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      instructions: instructions ?? this.instructions,
      colorHex: colorHex ?? this.colorHex,
      takenToday: takenToday ?? this.takenToday,
    );
  }
}

class VitalReading {
  final String id;
  final String type; // heart_rate, blood_pressure, blood_glucose, weight
  final double value;
  final double? secondaryValue;
  final String unit;
  final String status; // normal | attention
  final String notes;
  final DateTime recordedAt;

  const VitalReading({
    required this.id,
    required this.type,
    required this.value,
    this.secondaryValue,
    required this.unit,
    this.status = 'normal',
    this.notes = '',
    required this.recordedAt,
  });

  factory VitalReading.fromJson(Map<String, dynamic> json) {
    return VitalReading(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'heart_rate',
      value: (json['value'] as num?)?.toDouble() ?? 0,
      secondaryValue: (json['secondaryValue'] as num?)?.toDouble(),
      unit: json['unit']?.toString() ?? '',
      status: json['status']?.toString() ?? 'normal',
      notes: json['notes']?.toString() ?? '',
      recordedAt: DateTime.tryParse(json['recordedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'value': value,
        if (secondaryValue != null) 'secondaryValue': secondaryValue,
        'unit': unit,
        'status': status,
        'notes': notes,
        'recordedAt': recordedAt.toIso8601String(),
      };

  String get displayValue {
    if (type == 'blood_pressure' && secondaryValue != null) {
      return '${value.round()}/${secondaryValue!.round()}';
    }
    if (type == 'weight') {
      return value.toStringAsFixed(1);
    }
    return value.round().toString();
  }

  static String labelForType(String type) {
    switch (type) {
      case 'heart_rate':
        return 'Heart Rate';
      case 'blood_pressure':
        return 'Blood Pressure';
      case 'blood_glucose':
        return 'Blood Sugar';
      case 'weight':
        return 'Weight';
      default:
        return type;
    }
  }

  static String defaultUnitForType(String type) {
    switch (type) {
      case 'heart_rate':
        return 'bpm';
      case 'blood_pressure':
        return 'mmHg';
      case 'blood_glucose':
        return 'mg/dL';
      case 'weight':
        return 'kg';
      default:
        return '';
    }
  }
}

class AppointmentItem {
  final String id;
  final String title;
  final String provider;
  final String specialty;
  final String location;
  final DateTime dateTime;
  final String notes;
  final bool completed;

  const AppointmentItem({
    required this.id,
    required this.title,
    required this.provider,
    required this.specialty,
    required this.location,
    required this.dateTime,
    this.notes = '',
    this.completed = false,
  });

  factory AppointmentItem.fromJson(Map<String, dynamic> json) {
    return AppointmentItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      provider: json['provider']?.toString() ?? '',
      specialty: json['specialty']?.toString() ?? 'General',
      location: json['location']?.toString() ?? '',
      dateTime: DateTime.tryParse(json['dateTime']?.toString() ?? '') ??
          DateTime.now(),
      notes: json['notes']?.toString() ?? '',
      completed: json['completed'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'provider': provider,
        'specialty': specialty,
        'location': location,
        'dateTime': dateTime.toIso8601String(),
        'notes': notes,
        'completed': completed,
      };

  AppointmentItem copyWith({bool? completed}) {
    return AppointmentItem(
      id: id,
      title: title,
      provider: provider,
      specialty: specialty,
      location: location,
      dateTime: dateTime,
      notes: notes,
      completed: completed ?? this.completed,
    );
  }
}

class CommunityEvent {
  final String id;
  final String title;
  final String description;
  final String provider;
  final String specialty;
  final String? venueId;
  final String venue;
  final String venueAddress;
  final String venueNotes;
  final String venueMapUrl;
  final int capacity;
  final int goingCount;
  final int maybeCount;
  final int notGoingCount;
  final int availableSpots;
  final String? myResponse; // 'going' | 'maybe' | 'not_going'
  final String imageUrl;
  final bool published;
  final DateTime dateTime;
  final bool completed;

  const CommunityEvent({
    required this.id,
    required this.title,
    this.description = '',
    this.provider = 'SeniorSync Center',
    this.specialty = 'Community Event',
    this.venueId,
    this.venue = '',
    this.venueAddress = '',
    this.venueNotes = '',
    this.venueMapUrl = '',
    this.capacity = 50,
    this.goingCount = 0,
    this.maybeCount = 0,
    this.notGoingCount = 0,
    this.availableSpots = 50,
    this.myResponse,
    this.imageUrl = '',
    this.published = true,
    required this.dateTime,
    this.completed = false,
  });

  String get effectiveMapUrl {
    if (venueMapUrl.trim().isNotEmpty) return venueMapUrl.trim();
    final q =
        [venue, venueAddress].where((s) => s.trim().isNotEmpty).join(', ');
    return 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(q)}';
  }

  factory CommunityEvent.fromJson(Map<String, dynamic> json) {
    final cap = (json['capacity'] as num?)?.toInt() ?? 50;
    final going = (json['goingCount'] as num?)?.toInt() ?? 0;
    return CommunityEvent(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description:
          json['description']?.toString() ?? json['notes']?.toString() ?? '',
      provider: json['provider']?.toString() ?? 'SeniorSync Center',
      specialty: json['specialty']?.toString() ?? 'Community Event',
      venueId: json['venueId']?.toString(),
      venue: json['venue']?.toString() ?? json['location']?.toString() ?? '',
      venueAddress: json['venueAddress']?.toString() ?? '',
      venueNotes: json['venueNotes']?.toString() ?? '',
      venueMapUrl: json['venueMapUrl']?.toString() ?? '',
      capacity: cap,
      goingCount: going,
      maybeCount: (json['maybeCount'] as num?)?.toInt() ?? 0,
      notGoingCount: (json['notGoingCount'] as num?)?.toInt() ?? 0,
      availableSpots: (json['availableSpots'] as num?)?.toInt() ??
          (cap - going).clamp(0, cap),
      myResponse: json['myResponse']?.toString(),
      imageUrl: json['imageUrl']?.toString() ?? '',
      published: json['published'] != false,
      dateTime: DateTime.tryParse(json['dateTime']?.toString() ?? '') ??
          DateTime.now(),
      completed: json['completed'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'provider': provider,
        'specialty': specialty,
        if (venueId != null) 'venueId': venueId,
        'venue': venue,
        'venueAddress': venueAddress,
        'venueNotes': venueNotes,
        'venueMapUrl': venueMapUrl,
        'capacity': capacity,
        'imageUrl': imageUrl,
        'published': published,
        'dateTime': dateTime.toIso8601String(),
        'completed': completed,
      };

  CommunityEvent copyWith({
    String? title,
    String? description,
    String? provider,
    String? specialty,
    String? venueId,
    String? venue,
    String? venueAddress,
    String? venueNotes,
    String? venueMapUrl,
    int? capacity,
    int? goingCount,
    int? maybeCount,
    int? notGoingCount,
    int? availableSpots,
    String? myResponse,
    String? imageUrl,
    bool? published,
    DateTime? dateTime,
    bool? completed,
  }) {
    return CommunityEvent(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      provider: provider ?? this.provider,
      specialty: specialty ?? this.specialty,
      venueId: venueId ?? this.venueId,
      venue: venue ?? this.venue,
      venueAddress: venueAddress ?? this.venueAddress,
      venueNotes: venueNotes ?? this.venueNotes,
      venueMapUrl: venueMapUrl ?? this.venueMapUrl,
      capacity: capacity ?? this.capacity,
      goingCount: goingCount ?? this.goingCount,
      maybeCount: maybeCount ?? this.maybeCount,
      notGoingCount: notGoingCount ?? this.notGoingCount,
      availableSpots: availableSpots ?? this.availableSpots,
      myResponse: myResponse ?? this.myResponse,
      imageUrl: imageUrl ?? this.imageUrl,
      published: published ?? this.published,
      dateTime: dateTime ?? this.dateTime,
      completed: completed ?? this.completed,
    );
  }
}

class CareContact {
  final String id;
  final String name;
  final String relationship;
  final String phone;
  final bool isPrimary;
  final bool isEmergency;
  final DateTime? lastNotifiedAt;

  const CareContact({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phone,
    this.isPrimary = false,
    this.isEmergency = true,
    this.lastNotifiedAt,
  });

  factory CareContact.fromJson(Map<String, dynamic> json) {
    return CareContact(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      relationship: json['relationship']?.toString() ?? 'Family',
      phone: json['phone']?.toString() ?? '',
      isPrimary: json['isPrimary'] == true,
      isEmergency: json['isEmergency'] != false,
      lastNotifiedAt: json['lastNotifiedAt'] != null
          ? DateTime.tryParse(json['lastNotifiedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'relationship': relationship,
        'phone': phone,
        'isPrimary': isPrimary,
        'isEmergency': isEmergency,
        'lastNotifiedAt': lastNotifiedAt?.toIso8601String(),
      };
}

class WellnessCheckin {
  final String id;
  final String mood; // great, okay, need_help
  final String note;
  final DateTime createdAt;

  const WellnessCheckin({
    required this.id,
    required this.mood,
    this.note = '',
    required this.createdAt,
  });

  factory WellnessCheckin.fromJson(Map<String, dynamic> json) {
    return WellnessCheckin(
      id: json['id']?.toString() ?? '',
      mood: json['mood']?.toString() ?? 'okay',
      note: json['note']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'mood': mood,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };
}

class SafetyAlert {
  final String id;
  final String type; // sos | check_in_help
  final String message;
  final String status; // active | resolved
  final DateTime createdAt;
  final DateTime? resolvedAt;

  const SafetyAlert({
    required this.id,
    required this.type,
    required this.message,
    required this.status,
    required this.createdAt,
    this.resolvedAt,
  });

  factory SafetyAlert.fromJson(Map<String, dynamic> json) {
    return SafetyAlert(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'sos',
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.tryParse(json['resolvedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'message': message,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'resolvedAt': resolvedAt?.toIso8601String(),
      };

  SafetyAlert copyWith({String? status, DateTime? resolvedAt}) {
    return SafetyAlert(
      id: id,
      type: type,
      message: message,
      status: status ?? this.status,
      createdAt: createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }
}

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String role; // 'senior' or 'caregiver'
  final int? age;
  final String phone;
  final String bloodType;
  final String medicalNotes;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.age,
    this.phone = '',
    this.bloodType = '',
    this.medicalNotes = '',
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Senior User',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'senior',
      age: json['age'] is num ? (json['age'] as num).toInt() : null,
      phone: json['phone']?.toString() ?? '',
      bloodType: json['bloodType']?.toString() ?? '',
      medicalNotes: json['medicalNotes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'age': age,
        'phone': phone,
        'bloodType': bloodType,
        'medicalNotes': medicalNotes,
      };

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : name;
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

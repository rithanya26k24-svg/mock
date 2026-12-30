import '../models/models.dart';

class DemoData {
  static UserProfile get seniorProfile => const UserProfile(
        id: 'user-senior-margaret',
        name: 'Margaret Chen',
        email: 'margaret@seniorsync.app',
        role: 'senior',
        age: 74,
        phone: '+1-555-0101',
        bloodType: 'O+',
        medicalNotes:
            'Mild hypertension, Type 2 diabetes managed with diet & oral medication. Penicillin allergy.',
      );

  static List<MedicationItem> get medications => const [
        MedicationItem(
          id: 'med-1',
          name: 'Lisinopril',
          dosage: '10 mg',
          timeOfDay: 'Morning',
          scheduledTime: '08:00',
          instructions: 'Take 1 tablet with a full glass of water.',
          colorHex: '#0F766E',
          takenToday: true,
        ),
        MedicationItem(
          id: 'med-2',
          name: 'Metformin',
          dosage: '500 mg',
          timeOfDay: 'Morning',
          scheduledTime: '08:30',
          instructions: 'Take with breakfast to prevent stomach upset.',
          colorHex: '#2563EB',
          takenToday: false,
        ),
        MedicationItem(
          id: 'med-3',
          name: 'Vitamin D3',
          dosage: '2000 IU',
          timeOfDay: 'Afternoon',
          scheduledTime: '13:00',
          instructions: 'Take after lunch.',
          colorHex: '#D97706',
          takenToday: false,
        ),
        MedicationItem(
          id: 'med-4',
          name: 'Atorvastatin',
          dosage: '20 mg',
          timeOfDay: 'Evening',
          scheduledTime: '20:00',
          instructions: 'Take 1 tablet after dinner.',
          colorHex: '#7C3AED',
          takenToday: false,
        ),
      ];

  static List<VitalReading> get vitals {
    final now = DateTime.now();
    DateTime ago(int days, int hour, [int minute = 0]) =>
        DateTime(now.year, now.month, now.day - days, hour, minute);

    return [
      VitalReading(id: 'v-hr-7', type: 'heart_rate', value: 72, unit: 'bpm', status: 'normal', notes: 'Calm morning check', recordedAt: ago(0, 8, 10)),
      VitalReading(id: 'v-hr-6', type: 'heart_rate', value: 74, unit: 'bpm', status: 'normal', notes: 'Evening check', recordedAt: ago(1, 19, 30)),
      VitalReading(id: 'v-hr-5', type: 'heart_rate', value: 71, unit: 'bpm', status: 'normal', notes: 'Morning check', recordedAt: ago(2, 8, 20)),
      VitalReading(id: 'v-hr-4', type: 'heart_rate', value: 78, unit: 'bpm', status: 'normal', notes: 'Afternoon check', recordedAt: ago(3, 14, 0)),
      VitalReading(id: 'v-hr-3', type: 'heart_rate', value: 70, unit: 'bpm', status: 'normal', notes: 'Resting reading', recordedAt: ago(4, 8, 10)),
      VitalReading(id: 'v-hr-2', type: 'heart_rate', value: 75, unit: 'bpm', status: 'normal', notes: 'After short walk', recordedAt: ago(5, 9, 0)),
      VitalReading(id: 'v-hr-1', type: 'heart_rate', value: 72, unit: 'bpm', status: 'normal', notes: 'Resting reading', recordedAt: ago(6, 8, 15)),

      VitalReading(id: 'v-bp-4', type: 'blood_pressure', value: 122, secondaryValue: 76, unit: 'mmHg', status: 'normal', notes: 'Good reading', recordedAt: ago(0, 8, 15)),
      VitalReading(id: 'v-bp-3', type: 'blood_pressure', value: 124, secondaryValue: 76, unit: 'mmHg', status: 'normal', notes: 'Morning check', recordedAt: ago(2, 8, 25)),
      VitalReading(id: 'v-bp-2', type: 'blood_pressure', value: 132, secondaryValue: 82, unit: 'mmHg', status: 'attention', notes: 'Slightly elevated after salty meal', recordedAt: ago(4, 18, 0)),
      VitalReading(id: 'v-bp-1', type: 'blood_pressure', value: 126, secondaryValue: 78, unit: 'mmHg', status: 'normal', notes: 'Seated 5 min prior', recordedAt: ago(5, 8, 20)),

      VitalReading(id: 'v-bg-3', type: 'blood_glucose', value: 108, unit: 'mg/dL', status: 'normal', notes: 'Fasting morning check', recordedAt: ago(0, 7, 50)),
      VitalReading(id: 'v-bg-2', type: 'blood_glucose', value: 128, unit: 'mg/dL', status: 'normal', notes: '2h after lunch', recordedAt: ago(2, 14, 30)),
      VitalReading(id: 'v-bg-1', type: 'blood_glucose', value: 112, unit: 'mg/dL', status: 'normal', notes: 'Fasting', recordedAt: ago(4, 7, 45)),

      VitalReading(id: 'v-wt-2', type: 'weight', value: 64.5, unit: 'kg', status: 'normal', notes: 'Weekly weigh-in', recordedAt: ago(0, 7, 30)),
      VitalReading(id: 'v-wt-1', type: 'weight', value: 64.8, unit: 'kg', status: 'normal', notes: 'Weekly weigh-in', recordedAt: ago(7, 7, 30)),
    ];
  }

  static List<AppointmentItem> get appointments {
    final now = DateTime.now();
    DateTime ahead(int days, int hour, [int minute = 0]) =>
        DateTime(now.year, now.month, now.day + days, hour, minute);

    return [
      AppointmentItem(
        id: 'appt-1',
        title: 'Annual Cardiac Checkup',
        provider: 'Dr. Elena Patel',
        specialty: 'Cardiology',
        location: 'Bayview Health Center, Suite 402',
        dateTime: ahead(2, 10, 30),
        notes: 'Bring blood pressure log and current medication list.',
      ),
      AppointmentItem(
        id: 'appt-3',
        title: 'Sunday Family Lunch',
        provider: 'David & Sarah Chen',
        specialty: 'Family Visit',
        location: 'Home',
        dateTime: ahead(4, 12, 30),
        notes: 'David bringing groceries and fresh fruit.',
      ),
      AppointmentItem(
        id: 'appt-2',
        title: 'Diabetes Follow-Up & Lab Review',
        provider: 'Dr. Michael Brooks',
        specialty: 'Primary Care',
        location: 'Oakridge Medical Plaza, Floor 2',
        dateTime: ahead(8, 14, 0),
        notes: 'Fasting blood draw completed 2 days prior.',
      ),
    ];
  }

  static List<CareContact> get contacts {
    final now = DateTime.now();
    return [
      CareContact(
        id: 'con-1',
        name: 'David Chen',
        relationship: 'Son (Primary Caregiver)',
        phone: '+1-555-0199',
        isPrimary: true,
        isEmergency: true,
        lastNotifiedAt: DateTime(now.year, now.month, now.day, 8, 15),
      ),
      CareContact(
        id: 'con-2',
        name: 'Sarah Chen',
        relationship: 'Daughter',
        phone: '+1-555-0142',
        isPrimary: false,
        isEmergency: true,
        lastNotifiedAt: now.subtract(const Duration(hours: 14)),
      ),
      const CareContact(
        id: 'con-3',
        name: 'Dr. Elena Patel',
        relationship: 'Cardiologist',
        phone: '+1-555-0177',
        isPrimary: false,
        isEmergency: false,
      ),
    ];
  }

  static List<WellnessCheckin> get checkins {
    final now = DateTime.now();
    return [
      WellnessCheckin(
        id: 'chk-2',
        mood: 'great',
        note: 'Feeling energetic this morning!',
        createdAt: DateTime(now.year, now.month, now.day, 8, 20),
      ),
      WellnessCheckin(
        id: 'chk-1',
        mood: 'great',
        note: 'Slept well and took my morning medicine on time.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}

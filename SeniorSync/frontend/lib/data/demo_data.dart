import '../models/models.dart';

class DemoData {
  static UserProfile get seniorProfile => const UserProfile(
        id: 'user-senior-margaret',
        name: 'Margaret Chen',
        email: 'user@seniorsync.app',
        role: 'user',
        age: 74,
        phone: '+1-555-0101',
        bloodType: 'O+',
        address: '142 Oakridge Avenue, Apt 3B',
        bio: 'Retired librarian who enjoys morning walks, gardening, and Sunday family lunches.',
        emergencyContactName: 'David Chen (Son)',
        emergencyContactPhone: '+1-555-0199',
        medicalNotes:
            'Mild hypertension, Type 2 diabetes managed with diet & oral medication. Penicillin allergy.',
      );

  static UserProfile get adminProfile => const UserProfile(
        id: 'admin-eleanor',
        name: 'Admin Eleanor',
        email: 'admin@seniorsync.app',
        role: 'admin',
        phone: '+1-555-0199',
      );

  static List<UserProfile> get adminUsersList => [
        UserProfile(
          id: 'user-helen-diaz',
          name: 'Helen Diaz',
          email: 'helen.diaz@seniorsync.app',
          role: 'user',
          age: 71,
          phone: '+1-555-0163',
          createdAt: DateTime.now().subtract(const Duration(hours: 18)),
        ),
        UserProfile(
          id: 'user-arthur-lee',
          name: 'Arthur Lee',
          email: 'arthur.lee@seniorsync.app',
          role: 'user',
          age: 79,
          phone: '+1-555-0148',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        UserProfile(
          id: 'user-senior-margaret',
          name: 'Margaret Chen',
          email: 'user@seniorsync.app',
          role: 'user',
          age: 74,
          phone: '+1-555-0101',
          bloodType: 'O+',
          createdAt: DateTime.now().subtract(const Duration(days: 12)),
        ),
        UserProfile(
          id: 'admin-eleanor',
          name: 'Admin Eleanor',
          email: 'admin@seniorsync.app',
          role: 'admin',
          phone: '+1-555-0199',
          createdAt: DateTime.now().subtract(const Duration(days: 45)),
        ),
      ];

  static List<VenueItem> get venues => const [
        VenueItem(
          id: 'venue-1',
          name: 'Oakridge Community Hall',
          address: '210 Oakridge Avenue',
          city: 'Oakridge',
          notes: 'Wheelchair ramp on West side. Free parking available.',
          capacity: 120,
        ),
        VenueItem(
          id: 'venue-2',
          name: 'Bayview Health Center',
          address: '450 Bayview Blvd, Suite 402',
          city: 'Bayview',
          notes: 'Elevator access directly to Suite 402.',
          capacity: 60,
        ),
      ];

  static List<CommunityEvent> get communityEvents {
    final now = DateTime.now();
    DateTime ahead(int days, int hour, [int minute = 0]) =>
        DateTime(now.year, now.month, now.day + days, hour, minute);

    return [
      CommunityEvent(
        id: 'adm-ev-1',
        title: 'Annual Cardiac Checkup Camp',
        description:
            'Complimentary blood pressure, pulse, and ECG screenings conducted by licensed cardiologists.',
        provider: 'Dr. Elena Patel',
        specialty: 'Health Screening',
        venueId: 'venue-2',
        venue: 'Bayview Health Center, Suite 402',
        venueAddress: '450 Bayview Blvd, Bayview',
        venueNotes: 'Elevator access directly to Suite 402.',
        capacity: 60,
        goingCount: 24,
        maybeCount: 5,
        notGoingCount: 2,
        availableSpots: 36,
        myResponse: 'going',
        imageUrl: '',
        published: true,
        dateTime: ahead(1, 10, 30),
      ),
      CommunityEvent(
        id: 'adm-ev-2',
        title: 'Community Morning Yoga',
        description:
            'Gentle chair yoga and balance stretching designed specifically for older adults.',
        provider: 'Oakridge Senior Center',
        specialty: 'Wellness Event',
        venueId: 'venue-1',
        venue: 'Oakridge Community Hall',
        venueAddress: '210 Oakridge Avenue, Oakridge',
        venueNotes: 'Wheelchair ramp on West side. Mats provided.',
        capacity: 30,
        goingCount: 18,
        maybeCount: 3,
        notGoingCount: 1,
        availableSpots: 12,
        imageUrl: '',
        published: true,
        dateTime: ahead(3, 9, 0),
      ),
      CommunityEvent(
        id: 'adm-ev-3',
        title: 'Seasonal Flu Vaccination Clinic',
        description:
            'Walk-in flu shots available for all registered SeniorSync members. Please bring your ID card.',
        provider: 'SeniorSync Care Team',
        specialty: 'Immunization',
        venueId: 'venue-1',
        venue: 'Oakridge Community Hall',
        venueAddress: '210 Oakridge Avenue, Oakridge',
        venueNotes: 'Free parking behind the main building.',
        capacity: 120,
        goingCount: 52,
        maybeCount: 8,
        notGoingCount: 0,
        availableSpots: 68,
        imageUrl: '',
        published: true,
        dateTime: ahead(5, 9, 30),
      ),
    ];
  }

  static List<AppointmentItem> get adminEvents => communityEvents
      .map(
        (e) => AppointmentItem(
          id: e.id,
          title: e.title,
          provider: e.provider,
          specialty: e.specialty,
          location: e.venue,
          dateTime: e.dateTime,
          notes: e.description,
          completed: e.completed,
        ),
      )
      .toList();

  static List<SafetyAlert> get adminAlerts => [
        SafetyAlert(
          id: 'alert-demo-1',
          type: 'sos',
          message: 'Margaret Chen requested a quick check-in callback.',
          status: 'active',
          createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
        ),
        SafetyAlert(
          id: 'alert-demo-2',
          type: 'check_in_help',
          message: 'Arthur Lee logged "Need Help" on morning check-in.',
          status: 'resolved',
          createdAt: DateTime.now().subtract(const Duration(hours: 6)),
          resolvedAt: DateTime.now().subtract(const Duration(hours: 5)),
        ),
      ];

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

  static List<AnnouncementItem> get announcements {
    final now = DateTime.now();
    return [
      AnnouncementItem(
        id: 'ann-1',
        title: 'Seasonal Flu Vaccination Clinic',
        message:
            'Complimentary flu shots are available this Friday from 9:00 AM to 2:00 PM at Oakridge Community Hall.',
        category: 'Health',
        priority: 'important',
        pinned: true,
        author: 'Admin Eleanor',
        createdAt: DateTime(now.year, now.month, now.day, 7, 30),
      ),
      AnnouncementItem(
        id: 'ann-3',
        title: 'Stay Hydrated During Warm Afternoons',
        message:
            'Keep a glass of water nearby and avoid long outdoor walks between 12 PM and 3 PM.',
        category: 'Wellness',
        priority: 'important',
        pinned: false,
        author: 'Care Team',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      AnnouncementItem(
        id: 'ann-2',
        title: 'Morning Walking Club Update',
        message:
            'Starting Monday, the walking group meets at 8:00 AM near the Garden Pavilion.',
        category: 'Community',
        priority: 'info',
        pinned: false,
        author: 'SeniorSync Team',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  static List<DashboardNotification> get notifications {
    final now = DateTime.now();
    return [
      DashboardNotification(
        id: 'notif-1',
        type: 'event_reminder',
        title: 'Tomorrow: Annual Cardiac Checkup',
        message: '10:30 AM with Dr. Elena Patel at Bayview Health Center.',
        scheduledFor: now.add(const Duration(days: 1)),
        read: false,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      DashboardNotification(
        id: 'notif-2',
        type: 'event_reminder',
        title: 'Upcoming: Community Morning Yoga',
        message: 'Starts in 3 days at 9:00 AM in Main Hall, Room B.',
        scheduledFor: now.add(const Duration(days: 3)),
        read: false,
        createdAt: now.subtract(const Duration(minutes: 40)),
      ),
      DashboardNotification(
        id: 'notif-3',
        type: 'announcement',
        title: 'Important: Seasonal Flu Clinic',
        message: 'Complimentary vaccination registration is now open.',
        scheduledFor: now,
        read: true,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<AttendanceRecord> get attendance {
    final now = DateTime.now();
    String key(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    return [
      AttendanceRecord(
        id: 'att-4',
        eventTitle: 'Morning Wellness Check-In',
        date: key(now.subtract(const Duration(days: 1))),
        status: 'present',
        note: 'Participated in walking club.',
        recordedAt: now.subtract(const Duration(days: 1)),
      ),
      AttendanceRecord(
        id: 'att-3',
        eventTitle: 'Nutrition Workshop',
        date: key(now.subtract(const Duration(days: 2))),
        status: 'excused',
        note: 'Lab appointment conflict.',
        recordedAt: now.subtract(const Duration(days: 2)),
      ),
      AttendanceRecord(
        id: 'att-2',
        eventTitle: 'Morning Wellness Check-In',
        date: key(now.subtract(const Duration(days: 3))),
        status: 'present',
        note: 'Checked in on time.',
        recordedAt: now.subtract(const Duration(days: 3)),
      ),
      AttendanceRecord(
        id: 'att-1',
        eventTitle: 'Morning Wellness Check-In',
        date: key(now.subtract(const Duration(days: 4))),
        status: 'present',
        note: 'Attended morning stretch group.',
        recordedAt: now.subtract(const Duration(days: 4)),
      ),
    ];
  }
}

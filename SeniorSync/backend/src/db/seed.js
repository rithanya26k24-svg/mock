const bcrypt = require('bcryptjs');

function isoDaysAgo(days, hour = 8, minute = 0) {
  const d = new Date();
  d.setDate(d.getDate() - days);
  d.setHours(hour, minute, 0, 0);
  return d.toISOString();
}

function isoDaysAhead(days, hour = 10, minute = 0) {
  const d = new Date();
  d.setDate(d.getDate() + days);
  d.setHours(hour, minute, 0, 0);
  return d.toISOString();
}

function todayDateKey() {
  const d = new Date();
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

function dateKeyDaysAgo(days) {
  const d = new Date();
  d.setDate(d.getDate() - days);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

function buildSeedData() {
  const today = todayDateKey();
  const demoSeniorId = 'user-senior-margaret';
  const passwordHash = bcrypt.hashSync('SeniorSync2026!', 10);

  return {
    users: [
      {
        id: demoSeniorId,
        name: 'Margaret Chen',
        email: 'user@seniorsync.app',
        passwordHash,
        role: 'user',
        age: 74,
        phone: '+1-555-0101',
        bloodType: 'O+',
        medicalNotes:
          'Mild hypertension, Type 2 diabetes managed with diet & oral medication. Penicillin allergy.',
        createdAt: isoDaysAgo(90, 9, 0),
      },
    ],
    medications: [
      {
        id: 'med-1',
        userId: demoSeniorId,
        name: 'Lisinopril',
        dosage: '10 mg',
        timeOfDay: 'Morning',
        scheduledTime: '08:00',
        instructions: 'Take 1 tablet with a full glass of water.',
        colorHex: '#0B5E58',
        takenDates: [today],
        active: true,
        createdAt: isoDaysAgo(60, 8, 0),
      },
      {
        id: 'med-2',
        userId: demoSeniorId,
        name: 'Metformin',
        dosage: '500 mg',
        timeOfDay: 'Morning',
        scheduledTime: '08:30',
        instructions: 'Take with breakfast to prevent stomach upset.',
        colorHex: '#1D4ED8',
        takenDates: [],
        active: true,
        createdAt: isoDaysAgo(60, 8, 5),
      },
      {
        id: 'med-3',
        userId: demoSeniorId,
        name: 'Vitamin D3',
        dosage: '2000 IU',
        timeOfDay: 'Afternoon',
        scheduledTime: '13:00',
        instructions: 'Take after lunch.',
        colorHex: '#B45309',
        takenDates: [],
        active: true,
        createdAt: isoDaysAgo(45, 13, 0),
      },
      {
        id: 'med-4',
        userId: demoSeniorId,
        name: 'Atorvastatin',
        dosage: '20 mg',
        timeOfDay: 'Evening',
        scheduledTime: '20:00',
        instructions: 'Take 1 tablet after dinner.',
        colorHex: '#6D28D9',
        takenDates: [],
        active: true,
        createdAt: isoDaysAgo(60, 20, 0),
      },
    ],
    vitals: [
      { id: 'vit-hr-1', userId: demoSeniorId, type: 'heart_rate', value: 72, unit: 'bpm', status: 'normal', notes: 'Resting morning reading', recordedAt: isoDaysAgo(6, 8, 15) },
      { id: 'vit-hr-2', userId: demoSeniorId, type: 'heart_rate', value: 75, unit: 'bpm', status: 'normal', notes: 'After short walk', recordedAt: isoDaysAgo(5, 9, 0) },
      { id: 'vit-hr-3', userId: demoSeniorId, type: 'heart_rate', value: 70, unit: 'bpm', status: 'normal', notes: 'Resting reading', recordedAt: isoDaysAgo(4, 8, 10) },
      { id: 'vit-hr-4', userId: demoSeniorId, type: 'heart_rate', value: 78, unit: 'bpm', status: 'normal', notes: 'Afternoon check', recordedAt: isoDaysAgo(3, 14, 0) },
      { id: 'vit-hr-5', userId: demoSeniorId, type: 'heart_rate', value: 71, unit: 'bpm', status: 'normal', notes: 'Morning check', recordedAt: isoDaysAgo(2, 8, 20) },
      { id: 'vit-hr-6', userId: demoSeniorId, type: 'heart_rate', value: 74, unit: 'bpm', status: 'normal', notes: 'Evening check', recordedAt: isoDaysAgo(1, 19, 30) },
      { id: 'vit-hr-7', userId: demoSeniorId, type: 'heart_rate', value: 72, unit: 'bpm', status: 'normal', notes: 'Calm morning check', recordedAt: isoDaysAgo(0, 8, 10) },
      { id: 'vit-bp-1', userId: demoSeniorId, type: 'blood_pressure', value: 126, secondaryValue: 78, unit: 'mmHg', status: 'normal', notes: 'Seated 5 min prior', recordedAt: isoDaysAgo(5, 8, 20) },
      { id: 'vit-bp-2', userId: demoSeniorId, type: 'blood_pressure', value: 132, secondaryValue: 82, unit: 'mmHg', status: 'attention', notes: 'Slightly elevated after salty meal', recordedAt: isoDaysAgo(4, 18, 0) },
      { id: 'vit-bp-3', userId: demoSeniorId, type: 'blood_pressure', value: 124, secondaryValue: 76, unit: 'mmHg', status: 'normal', notes: 'Morning check', recordedAt: isoDaysAgo(2, 8, 25) },
      { id: 'vit-bp-4', userId: demoSeniorId, type: 'blood_pressure', value: 122, secondaryValue: 76, unit: 'mmHg', status: 'normal', notes: 'Good reading', recordedAt: isoDaysAgo(0, 8, 15) },
      { id: 'vit-bg-1', userId: demoSeniorId, type: 'blood_glucose', value: 112, unit: 'mg/dL', status: 'normal', notes: 'Fasting', recordedAt: isoDaysAgo(4, 7, 45) },
      { id: 'vit-bg-2', userId: demoSeniorId, type: 'blood_glucose', value: 128, unit: 'mg/dL', status: 'normal', notes: '2h after lunch', recordedAt: isoDaysAgo(2, 14, 30) },
      { id: 'vit-bg-3', userId: demoSeniorId, type: 'blood_glucose', value: 108, unit: 'mg/dL', status: 'normal', notes: 'Fasting morning check', recordedAt: isoDaysAgo(0, 7, 50) },
      { id: 'vit-wt-1', userId: demoSeniorId, type: 'weight', value: 64.8, unit: 'kg', status: 'normal', notes: 'Weekly weigh-in', recordedAt: isoDaysAgo(7, 7, 30) },
      { id: 'vit-wt-2', userId: demoSeniorId, type: 'weight', value: 64.5, unit: 'kg', status: 'normal', notes: 'Weekly weigh-in', recordedAt: isoDaysAgo(0, 7, 30) },
    ],
    appointments: [
      {
        id: 'appt-1',
        userId: demoSeniorId,
        title: 'Annual Cardiac Checkup',
        provider: 'Dr. Elena Patel',
        specialty: 'Cardiology',
        location: 'Bayview Health Center, Suite 402',
        dateTime: isoDaysAhead(1, 10, 30),
        notes: 'Bring blood pressure log and current medication list.',
        completed: false,
        createdAt: isoDaysAgo(14, 11, 0),
      },
      {
        id: 'appt-3',
        userId: demoSeniorId,
        title: 'Community Morning Yoga',
        provider: 'Oakridge Senior Center',
        specialty: 'Wellness Event',
        location: 'Main Hall, Room B',
        dateTime: isoDaysAhead(3, 9, 0),
        notes: 'Gentle chair yoga and stretching session.',
        completed: false,
        createdAt: isoDaysAgo(5, 10, 0),
      },
      {
        id: 'appt-2',
        userId: demoSeniorId,
        title: 'Diabetes Follow-Up & Lab Review',
        provider: 'Dr. Michael Brooks',
        specialty: 'Primary Care',
        location: 'Oakridge Medical Plaza, Floor 2',
        dateTime: isoDaysAhead(6, 14, 0),
        notes: 'Fasting blood draw completed 2 days prior.',
        completed: false,
        createdAt: isoDaysAgo(10, 15, 0),
      },
    ],
    announcements: [
      {
        id: 'ann-1',
        title: 'Seasonal Flu Vaccination Clinic',
        message:
          'Complimentary flu shots are available this Friday from 9:00 AM to 2:00 PM at Oakridge Community Hall. Please bring your SeniorSync ID.',
        category: 'Health',
        priority: 'important',
        pinned: true,
        author: 'Admin Eleanor',
        createdAt: isoDaysAgo(0, 7, 30),
      },
      {
        id: 'ann-2',
        title: 'Morning Walking Club Schedule Update',
        message:
          'Starting next Monday, the walking group meets at 8:00 AM near the Garden Pavilion instead of the East Gate.',
        category: 'Community',
        priority: 'info',
        pinned: false,
        author: 'SeniorSync Team',
        createdAt: isoDaysAgo(2, 11, 0),
      },
      {
        id: 'ann-3',
        title: 'Stay Hydrated During Warm Afternoons',
        message:
          'Temperatures are expected to rise this week. Remember to keep a glass of water nearby and avoid long outdoor walks between 12 PM and 3 PM.',
        category: 'Wellness',
        priority: 'important',
        pinned: false,
        author: 'Care Team',
        createdAt: isoDaysAgo(1, 9, 0),
      },
    ],
    notifications: [
      {
        id: 'notif-1',
        userId: demoSeniorId,
        type: 'event_reminder',
        title: 'Tomorrow: Annual Cardiac Checkup',
        message: '10:30 AM with Dr. Elena Patel at Bayview Health Center.',
        scheduledFor: isoDaysAhead(1, 9, 0),
        read: false,
        createdAt: isoDaysAgo(0, 8, 0),
      },
      {
        id: 'notif-2',
        userId: demoSeniorId,
        type: 'event_reminder',
        title: 'Upcoming: Community Morning Yoga',
        message: 'Starts in 3 days at 9:00 AM in Main Hall, Room B.',
        scheduledFor: isoDaysAhead(3, 8, 0),
        read: false,
        createdAt: isoDaysAgo(0, 8, 30),
      },
      {
        id: 'notif-3',
        userId: demoSeniorId,
        type: 'announcement',
        title: 'Important Announcement: Flu Clinic',
        message: 'Registration is open for Friday’s vaccination clinic.',
        scheduledFor: isoDaysAgo(0, 7, 30),
        read: true,
        createdAt: isoDaysAgo(1, 15, 0),
      },
    ],
    attendance: [
      {
        id: 'att-1',
        userId: demoSeniorId,
        eventTitle: 'Morning Wellness Check-In',
        date: dateKeyDaysAgo(4),
        status: 'present',
        note: 'Attended morning stretch group.',
        recordedAt: isoDaysAgo(4, 9, 5),
      },
      {
        id: 'att-2',
        userId: demoSeniorId,
        eventTitle: 'Morning Wellness Check-In',
        date: dateKeyDaysAgo(3),
        status: 'present',
        note: 'Checked in on time.',
        recordedAt: isoDaysAgo(3, 9, 0),
      },
      {
        id: 'att-3',
        userId: demoSeniorId,
        eventTitle: 'Nutrition Workshop',
        date: dateKeyDaysAgo(2),
        status: 'excused',
        note: 'Lab appointment conflict.',
        recordedAt: isoDaysAgo(2, 10, 0),
      },
      {
        id: 'att-4',
        userId: demoSeniorId,
        eventTitle: 'Morning Wellness Check-In',
        date: dateKeyDaysAgo(1),
        status: 'present',
        note: 'Participated in walking club.',
        recordedAt: isoDaysAgo(1, 8, 15),
      },
    ],
    contacts: [
      {
        id: 'con-1',
        userId: demoSeniorId,
        name: 'David Chen',
        relationship: 'Son (Primary Contact)',
        phone: '+1-555-0199',
        isPrimary: true,
        isEmergency: true,
        lastNotifiedAt: isoDaysAgo(0, 8, 15),
      },
      {
        id: 'con-2',
        userId: demoSeniorId,
        name: 'Sarah Chen',
        relationship: 'Daughter',
        phone: '+1-555-0142',
        isPrimary: false,
        isEmergency: true,
        lastNotifiedAt: isoDaysAgo(1, 19, 30),
      },
      {
        id: 'con-3',
        userId: demoSeniorId,
        name: 'Dr. Elena Patel',
        relationship: 'Cardiologist',
        phone: '+1-555-0177',
        isPrimary: false,
        isEmergency: false,
        lastNotifiedAt: null,
      },
    ],
    checkins: [
      {
        id: 'chk-1',
        userId: demoSeniorId,
        mood: 'great',
        note: 'Slept well and took my morning medicine on time.',
        createdAt: isoDaysAgo(1, 9, 0),
      },
      {
        id: 'chk-2',
        userId: demoSeniorId,
        mood: 'great',
        note: 'Feeling energetic this morning!',
        createdAt: isoDaysAgo(0, 8, 20),
      },
    ],
    alerts: [],
  };
}

module.exports = { buildSeedData, todayDateKey };

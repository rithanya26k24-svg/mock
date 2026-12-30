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

function buildSeedData() {
  const today = todayDateKey();
  const demoSeniorId = 'user-senior-margaret';
  const passwordHash = bcrypt.hashSync('SeniorSync2026!', 10);

  return {
    users: [
      {
        id: demoSeniorId,
        name: 'Margaret Chen',
        email: 'margaret@seniorsync.app',
        passwordHash,
        role: 'senior',
        age: 74,
        phone: '+1-555-0101',
        bloodType: 'O+',
        medicalNotes: 'Mild hypertension, Type 2 diabetes managed with diet & oral medication. Penicillin allergy.',
        createdAt: isoDaysAgo(90, 9, 0),
      },
      {
        id: 'user-caregiver-david',
        name: 'David Chen',
        email: 'david@seniorsync.app',
        passwordHash,
        role: 'caregiver',
        phone: '+1-555-0199',
        linkedSeniorId: demoSeniorId,
        createdAt: isoDaysAgo(90, 9, 15),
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
        colorHex: '#0F766E',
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
        colorHex: '#2563EB',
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
        colorHex: '#D97706',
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
        colorHex: '#7C3AED',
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
        dateTime: isoDaysAhead(2, 10, 30),
        notes: 'Bring blood pressure log and current medication list.',
        completed: false,
        createdAt: isoDaysAgo(14, 11, 0),
      },
      {
        id: 'appt-2',
        userId: demoSeniorId,
        title: 'Diabetes Follow-Up & Lab Review',
        provider: 'Dr. Michael Brooks',
        specialty: 'Primary Care',
        location: 'Oakridge Medical Plaza, Floor 2',
        dateTime: isoDaysAhead(8, 14, 0),
        notes: 'Fasting blood draw completed 2 days prior.',
        completed: false,
        createdAt: isoDaysAgo(10, 15, 0),
      },
      {
        id: 'appt-3',
        userId: demoSeniorId,
        title: 'Sunday Family Lunch',
        provider: 'David & Sarah Chen',
        specialty: 'Family Visit',
        location: 'Home',
        dateTime: isoDaysAhead(4, 12, 30),
        notes: 'David bringing groceries and fresh fruit.',
        completed: false,
        createdAt: isoDaysAgo(3, 18, 0),
      },
    ],
    contacts: [
      {
        id: 'con-1',
        userId: demoSeniorId,
        name: 'David Chen',
        relationship: 'Son (Primary Caregiver)',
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

const { User } = require('../models/User');
const { Event } = require('../models/Event');
const { Attendance } = require('../models/Attendance');

function daysAhead(days, hour = 10, minute = 0) {
  const d = new Date();
  d.setDate(d.getDate() + days);
  d.setHours(hour, minute, 0, 0);
  return d;
}

function dateKeyDaysAgo(days) {
  const d = new Date();
  d.setDate(d.getDate() - days);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

async function seedDemoUsers() {
  const userEmail = 'user@seniorsync.app';
  const adminEmail = 'admin@seniorsync.app';

  let standardUser = await User.findOne({ email: userEmail });
  if (!standardUser) {
    const passwordHash = await User.hashPassword('SeniorSync2026!');
    standardUser = await User.create({
      name: 'Margaret Chen',
      email: userEmail,
      passwordHash,
      role: 'user',
      age: 74,
      phone: '+1-555-0101',
      bloodType: 'O+',
      medicalNotes:
        'Mild hypertension, Type 2 diabetes managed with diet & oral medication. Penicillin allergy.',
    });
  }

  let adminUser = await User.findOne({ email: adminEmail });
  if (!adminUser) {
    const passwordHash = await User.hashPassword('AdminSync2026!');
    adminUser = await User.create({
      name: 'Admin Eleanor',
      email: adminEmail,
      passwordHash,
      role: 'admin',
      phone: '+1-555-0199',
    });
  } else if (adminUser.role !== 'admin') {
    adminUser.role = 'admin';
    await adminUser.save();
  }

  // Seed initial MongoDB Events & Attendance records if collections are empty.
  const eventCount = await Event.countDocuments();
  if (eventCount === 0) {
    await Event.create([
      {
        title: 'Annual Cardiac Checkup Camp',
        description:
          'Complimentary blood pressure, pulse, and ECG screenings conducted by licensed cardiologists.',
        provider: 'Dr. Elena Patel',
        specialty: 'Health Screening',
        venue: 'Bayview Health Center, Suite 402',
        capacity: 60,
        imageUrl: 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800',
        published: true,
        dateTime: daysAhead(1, 10, 30),
        createdBy: adminUser._id.toString(),
      },
      {
        title: 'Community Morning Yoga',
        description:
          'Gentle chair yoga and balance stretching designed specifically for older adults.',
        provider: 'Oakridge Senior Center',
        specialty: 'Wellness Event',
        venue: 'Main Hall, Room B',
        capacity: 30,
        imageUrl: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800',
        published: true,
        dateTime: daysAhead(3, 9, 0),
        createdBy: adminUser._id.toString(),
      },
      {
        title: 'Seasonal Flu Vaccination Clinic',
        description:
          'Walk-in flu shots available for all registered SeniorSync members. Please bring your member ID.',
        provider: 'SeniorSync Care Team',
        specialty: 'Immunization',
        venue: 'Oakridge Community Hall',
        capacity: 120,
        imageUrl: 'https://images.unsplash.com/photo-1584515933487-779824d29309?w=800',
        published: true,
        dateTime: daysAhead(5, 9, 30),
        createdBy: adminUser._id.toString(),
      },
    ]);
  }

  const attendanceCount = await Attendance.countDocuments();
  if (attendanceCount === 0) {
    await Attendance.create([
      {
        userId: standardUser._id.toString(),
        eventTitle: 'Morning Wellness Check-In',
        date: dateKeyDaysAgo(1),
        status: 'present',
        note: 'Attended on time.',
      },
      {
        userId: standardUser._id.toString(),
        eventTitle: 'Nutrition Workshop',
        date: dateKeyDaysAgo(2),
        status: 'present',
        note: 'Great participation.',
      },
      {
        userId: standardUser._id.toString(),
        eventTitle: 'Walking Club',
        date: dateKeyDaysAgo(3),
        status: 'excused',
        note: 'Doctor appointment conflict.',
      },
    ]);
  }

  return { standardUser, adminUser };
}

module.exports = { seedDemoUsers };

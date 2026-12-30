const express = require('express');
const { loadDb } = require('../db/store');
const { todayDateKey } = require('../db/seed');
const { User } = require('../models/User');
const { authRequired } = require('../middleware/auth');

const router = express.Router();

function buildGreeting(firstName) {
  const hour = new Date().getHours();
  if (hour < 12) return `Good morning, ${firstName}`;
  if (hour < 17) return `Good afternoon, ${firstName}`;
  return `Good evening, ${firstName}`;
}

router.get('/', authRequired, async (req, res) => {
  const db = loadDb();
  const uid = req.targetUserId;
  const today = todayDateKey();

  let seniorProfile = req.user;
  if (req.user.linkedSeniorId && req.user.linkedSeniorId !== req.user.id) {
    try {
      const linked = await User.findById(req.user.linkedSeniorId);
      if (linked) seniorProfile = linked.toSafeObject();
    } catch (_) {
      // Fallback to authenticated user profile.
    }
  }

  const firstName =
    (seniorProfile?.name || 'Friend').trim().split(/\s+/)[0] || 'Friend';

  const medications = db.medications
    .filter((m) => m.userId === uid && m.active !== false)
    .sort((a, b) => a.scheduledTime.localeCompare(b.scheduledTime))
    .map((m) => ({
      ...m,
      takenToday: Array.isArray(m.takenDates) && m.takenDates.includes(today),
    }));

  const vitals = db.vitals
    .filter((v) => v.userId === uid)
    .sort((a, b) => new Date(b.recordedAt) - new Date(a.recordedAt));

  const latestByType = {};
  for (const v of vitals) {
    if (!latestByType[v.type]) latestByType[v.type] = v;
  }

  const upcomingEvents = db.appointments
    .filter((a) => a.userId === uid && !a.completed)
    .sort((a, b) => new Date(a.dateTime) - new Date(b.dateTime));

  const announcements = (Array.isArray(db.announcements) ? db.announcements : [])
    .slice()
    .sort((a, b) => {
      if (Boolean(b.pinned) !== Boolean(a.pinned)) {
        return Number(Boolean(b.pinned)) - Number(Boolean(a.pinned));
      }
      return new Date(b.createdAt) - new Date(a.createdAt);
    });

  const userNotifications = (
    Array.isArray(db.notifications) ? db.notifications : []
  )
    .filter((n) => n.userId === uid)
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

  const eventReminders = userNotifications
    .filter((n) => n.type === 'event_reminder')
    .sort((a, b) => new Date(a.scheduledFor) - new Date(b.scheduledFor));

  const userAttendance = (Array.isArray(db.attendance) ? db.attendance : [])
    .filter((r) => r.userId === uid)
    .sort((a, b) => new Date(b.recordedAt) - new Date(a.recordedAt));

  const attendancePresent = userAttendance.filter(
    (r) => r.status === 'present'
  ).length;
  const attendanceTotal = userAttendance.length;
  const attendanceRate =
    attendanceTotal === 0
      ? 100
      : Math.round((attendancePresent / attendanceTotal) * 100);

  const checkins = db.checkins
    .filter((c) => c.userId === uid)
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

  const activeAlerts = db.alerts
    .filter((a) => a.userId === uid && a.status === 'active')
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

  const contacts = db.contacts.filter((c) => c.userId === uid);
  const takenCount = medications.filter((m) => m.takenToday).length;
  const unreadNotifications = userNotifications.filter((n) => !n.read).length;

  return res.json({
    date: today,
    greeting: buildGreeting(firstName),
    senior: seniorProfile,
    summary: {
      medicationsTotal: medications.length,
      medicationsTaken: takenCount,
      upcomingAppointmentsCount: upcomingEvents.length,
      upcomingEventsCount: upcomingEvents.length,
      unreadNotificationsCount: unreadNotifications,
      attendanceRate,
      attendancePresentCount: attendancePresent,
      attendanceTotalCount: attendanceTotal,
      activeAlertsCount: activeAlerts.length,
      contactsCount: contacts.length,
    },
    upcomingEvents: upcomingEvents.slice(0, 5),
    announcements: announcements.slice(0, 5),
    eventReminders: eventReminders.slice(0, 5),
    notifications: userNotifications.slice(0, 10),
    nextMedication:
      medications.find((m) => !m.takenToday) || medications[0] || null,
    latestVitals: latestByType,
    nextAppointment: upcomingEvents[0] || null,
    latestCheckin: checkins[0] || null,
    activeAlerts,
  });
});

module.exports = router;

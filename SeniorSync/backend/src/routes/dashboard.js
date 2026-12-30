const express = require('express');
const { loadDb } = require('../db/store');
const { todayDateKey } = require('../db/seed');
const { User } = require('../models/User');
const { authRequired } = require('../middleware/auth');

const router = express.Router();

router.get('/', authRequired, async (req, res) => {
  const db = loadDb();
  const uid = req.targetUserId;
  const today = todayDateKey();

  let seniorProfile = req.user;
  if (req.user.role === 'caregiver' && req.targetUserId !== req.user.id) {
    try {
      const linked = await User.findById(req.targetUserId);
      if (linked) seniorProfile = linked.toSafeObject();
    } catch (_) {
      // Fallback to authenticated caregiver profile if lookup fails.
    }
  }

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

  const upcomingAppointments = db.appointments
    .filter((a) => a.userId === uid && !a.completed)
    .sort((a, b) => new Date(a.dateTime) - new Date(b.dateTime));

  const checkins = db.checkins
    .filter((c) => c.userId === uid)
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

  const activeAlerts = db.alerts
    .filter((a) => a.userId === uid && a.status === 'active')
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

  const contacts = db.contacts.filter((c) => c.userId === uid);
  const takenCount = medications.filter((m) => m.takenToday).length;

  return res.json({
    date: today,
    senior: seniorProfile,
    summary: {
      medicationsTotal: medications.length,
      medicationsTaken: takenCount,
      upcomingAppointmentsCount: upcomingAppointments.length,
      activeAlertsCount: activeAlerts.length,
      contactsCount: contacts.length,
    },
    nextMedication:
      medications.find((m) => !m.takenToday) || medications[0] || null,
    latestVitals: latestByType,
    nextAppointment: upcomingAppointments[0] || null,
    latestCheckin: checkins[0] || null,
    activeAlerts,
  });
});

module.exports = router;

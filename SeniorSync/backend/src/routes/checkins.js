const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { loadDb, saveDb } = require('../db/store');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

router.get('/', (req, res) => {
  const db = loadDb();
  const items = db.checkins
    .filter((c) => c.userId === req.targetUserId)
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
  return res.json({ checkins: items });
});

router.post('/', (req, res) => {
  const { mood, note } = req.body || {};
  const allowed = ['great', 'okay', 'need_help'];
  const normalizedMood = allowed.includes(mood) ? mood : 'okay';
  const now = new Date().toISOString();

  const checkin = {
    id: uuidv4(),
    userId: req.targetUserId,
    mood: normalizedMood,
    note: note ? String(note).trim() : '',
    createdAt: now,
  };

  const db = loadDb();
  db.checkins.push(checkin);

  // Update caregiver notification timestamp to reflect real-time sync.
  db.contacts
    .filter((c) => c.userId === req.targetUserId && c.isEmergency)
    .forEach((c) => {
      c.lastNotifiedAt = now;
    });

  // If the senior selects "need_help", also record a caregiver alert automatically.
  let createdAlert = null;
  if (normalizedMood === 'need_help') {
    createdAlert = {
      id: uuidv4(),
      userId: req.targetUserId,
      type: 'check_in_help',
      message: note ? String(note).trim() : 'Daily check-in requested assistance.',
      status: 'active',
      createdAt: now,
      resolvedAt: null,
    };
    db.alerts.push(createdAlert);
  }

  saveDb(db);
  return res.status(201).json({ checkin, alert: createdAlert });
});

module.exports = router;

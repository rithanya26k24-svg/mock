const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { loadDb, saveDb } = require('../db/store');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

router.get('/', (req, res) => {
  const db = loadDb();
  const items = db.alerts
    .filter((a) => a.userId === req.targetUserId)
    .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
  return res.json({ alerts: items });
});

router.post('/', (req, res) => {
  const { type, message } = req.body || {};
  const now = new Date().toISOString();
  const alert = {
    id: uuidv4(),
    userId: req.targetUserId,
    type: type || 'sos',
    message: message
      ? String(message).trim()
      : 'Emergency SOS triggered from SeniorSync app.',
    status: 'active',
    createdAt: now,
    resolvedAt: null,
  };

  const db = loadDb();
  db.alerts.push(alert);

  const notifiedContacts = db.contacts.filter(
    (c) => c.userId === req.targetUserId && c.isEmergency
  );
  notifiedContacts.forEach((c) => {
    c.lastNotifiedAt = now;
  });

  saveDb(db);
  return res.status(201).json({
    alert,
    notifiedCount: notifiedContacts.length,
    notifiedContacts: notifiedContacts.map((c) => ({
      id: c.id,
      name: c.name,
      phone: c.phone,
    })),
  });
});

router.patch('/:id/resolve', (req, res) => {
  const db = loadDb();
  const alert = db.alerts.find(
    (a) => a.id === req.params.id && a.userId === req.targetUserId
  );
  if (!alert) {
    return res.status(404).json({ error: 'Alert not found' });
  }
  alert.status = 'resolved';
  alert.resolvedAt = new Date().toISOString();
  saveDb(db);
  return res.json({ alert });
});

module.exports = router;

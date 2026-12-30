const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { loadDb, saveDb } = require('../db/store');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

router.get('/', (req, res) => {
  const db = loadDb();
  const items = db.appointments
    .filter((a) => a.userId === req.targetUserId)
    .sort((a, b) => new Date(a.dateTime) - new Date(b.dateTime));
  return res.json({ appointments: items });
});

router.post('/', (req, res) => {
  const { title, provider, specialty, location, dateTime, notes } = req.body || {};
  if (!title || !dateTime) {
    return res.status(400).json({ error: 'Title and dateTime are required' });
  }
  const appt = {
    id: uuidv4(),
    userId: req.targetUserId,
    title: String(title).trim(),
    provider: provider ? String(provider).trim() : 'Healthcare Provider',
    specialty: specialty ? String(specialty).trim() : 'General',
    location: location ? String(location).trim() : '',
    dateTime: new Date(dateTime).toISOString(),
    notes: notes ? String(notes).trim() : '',
    completed: false,
    createdAt: new Date().toISOString(),
  };
  const db = loadDb();
  db.appointments.push(appt);
  saveDb(db);
  return res.status(201).json({ appointment: appt });
});

router.patch('/:id', (req, res) => {
  const db = loadDb();
  const appt = db.appointments.find(
    (a) => a.id === req.params.id && a.userId === req.targetUserId
  );
  if (!appt) {
    return res.status(404).json({ error: 'Appointment not found' });
  }
  const { title, provider, specialty, location, dateTime, notes, completed } =
    req.body || {};
  if (title !== undefined) appt.title = String(title).trim();
  if (provider !== undefined) appt.provider = String(provider).trim();
  if (specialty !== undefined) appt.specialty = String(specialty).trim();
  if (location !== undefined) appt.location = String(location).trim();
  if (dateTime !== undefined) appt.dateTime = new Date(dateTime).toISOString();
  if (notes !== undefined) appt.notes = String(notes).trim();
  if (completed !== undefined) appt.completed = Boolean(completed);
  saveDb(db);
  return res.json({ appointment: appt });
});

router.delete('/:id', (req, res) => {
  const db = loadDb();
  const before = db.appointments.length;
  db.appointments = db.appointments.filter(
    (a) => !(a.id === req.params.id && a.userId === req.targetUserId)
  );
  if (db.appointments.length === before) {
    return res.status(404).json({ error: 'Appointment not found' });
  }
  saveDb(db);
  return res.json({ deleted: true });
});

module.exports = router;

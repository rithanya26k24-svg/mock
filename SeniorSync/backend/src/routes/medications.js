const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { loadDb, saveDb } = require('../db/store');
const { todayDateKey } = require('../db/seed');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

function decorateMedication(med, today) {
  return {
    ...med,
    takenToday: Array.isArray(med.takenDates) && med.takenDates.includes(today),
  };
}

router.get('/', (req, res) => {
  const db = loadDb();
  const today = todayDateKey();
  const items = db.medications
    .filter((m) => m.userId === req.targetUserId && m.active !== false)
    .sort((a, b) => a.scheduledTime.localeCompare(b.scheduledTime))
    .map((m) => decorateMedication(m, today));
  return res.json({ medications: items, date: today });
});

router.post('/', (req, res) => {
  const { name, dosage, timeOfDay, scheduledTime, instructions, colorHex } =
    req.body || {};
  if (!name || !dosage) {
    return res.status(400).json({ error: 'Name and dosage are required' });
  }
  const db = loadDb();
  const med = {
    id: uuidv4(),
    userId: req.targetUserId,
    name: String(name).trim(),
    dosage: String(dosage).trim(),
    timeOfDay: timeOfDay || 'Morning',
    scheduledTime: scheduledTime || '08:00',
    instructions: instructions ? String(instructions).trim() : '',
    colorHex: colorHex || '#0F766E',
    takenDates: [],
    active: true,
    createdAt: new Date().toISOString(),
  };
  db.medications.push(med);
  saveDb(db);
  return res.status(201).json({ medication: decorateMedication(med, todayDateKey()) });
});

router.put('/:id', (req, res) => {
  const db = loadDb();
  const idx = db.medications.findIndex(
    (m) => m.id === req.params.id && m.userId === req.targetUserId
  );
  if (idx === -1) {
    return res.status(404).json({ error: 'Medication not found' });
  }
  const current = db.medications[idx];
  const { name, dosage, timeOfDay, scheduledTime, instructions, colorHex } =
    req.body || {};
  db.medications[idx] = {
    ...current,
    name: name !== undefined ? String(name).trim() : current.name,
    dosage: dosage !== undefined ? String(dosage).trim() : current.dosage,
    timeOfDay: timeOfDay !== undefined ? timeOfDay : current.timeOfDay,
    scheduledTime:
      scheduledTime !== undefined ? scheduledTime : current.scheduledTime,
    instructions:
      instructions !== undefined ? String(instructions).trim() : current.instructions,
    colorHex: colorHex !== undefined ? colorHex : current.colorHex,
  };
  saveDb(db);
  return res.json({
    medication: decorateMedication(db.medications[idx], todayDateKey()),
  });
});

router.post('/:id/toggle', (req, res) => {
  const db = loadDb();
  const med = db.medications.find(
    (m) => m.id === req.params.id && m.userId === req.targetUserId
  );
  if (!med) {
    return res.status(404).json({ error: 'Medication not found' });
  }
  const dateKey = (req.body && req.body.date) || todayDateKey();
  if (!Array.isArray(med.takenDates)) med.takenDates = [];
  const exists = med.takenDates.includes(dateKey);
  if (exists) {
    med.takenDates = med.takenDates.filter((d) => d !== dateKey);
  } else {
    med.takenDates.push(dateKey);
  }
  saveDb(db);
  return res.json({ medication: decorateMedication(med, todayDateKey()) });
});

router.delete('/:id', (req, res) => {
  const db = loadDb();
  const before = db.medications.length;
  db.medications = db.medications.filter(
    (m) => !(m.id === req.params.id && m.userId === req.targetUserId)
  );
  if (db.medications.length === before) {
    return res.status(404).json({ error: 'Medication not found' });
  }
  saveDb(db);
  return res.json({ deleted: true });
});

module.exports = router;

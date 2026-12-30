const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { loadDb, saveDb } = require('../db/store');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

const DEFAULT_UNITS = {
  heart_rate: 'bpm',
  blood_pressure: 'mmHg',
  blood_glucose: 'mg/dL',
  weight: 'kg',
};

function evaluateStatus(type, value, secondaryValue) {
  if (type === 'heart_rate') {
    if (value < 55 || value > 105) return 'attention';
    return 'normal';
  }
  if (type === 'blood_pressure') {
    const sys = value;
    const dia = secondaryValue ?? 75;
    if (sys >= 130 || dia >= 85 || sys < 90 || dia < 55) return 'attention';
    return 'normal';
  }
  if (type === 'blood_glucose') {
    if (value < 70 || value > 160) return 'attention';
    return 'normal';
  }
  return 'normal';
}

router.get('/', (req, res) => {
  const db = loadDb();
  const typeFilter = req.query.type;
  let items = db.vitals.filter((v) => v.userId === req.targetUserId);
  if (typeFilter) {
    items = items.filter((v) => v.type === typeFilter);
  }
  items.sort((a, b) => new Date(b.recordedAt) - new Date(a.recordedAt));
  return res.json({ vitals: items });
});

router.post('/', (req, res) => {
  const { type, value, secondaryValue, unit, notes, recordedAt } = req.body || {};
  if (!type || value === undefined || value === null || Number.isNaN(Number(value))) {
    return res.status(400).json({ error: 'Valid vital type and numeric value are required' });
  }
  const numVal = Number(value);
  const numSec =
    secondaryValue !== undefined && secondaryValue !== null && secondaryValue !== ''
      ? Number(secondaryValue)
      : undefined;

  const entry = {
    id: uuidv4(),
    userId: req.targetUserId,
    type: String(type),
    value: numVal,
    ...(numSec !== undefined && !Number.isNaN(numSec) ? { secondaryValue: numSec } : {}),
    unit: unit || DEFAULT_UNITS[type] || '',
    status: evaluateStatus(type, numVal, numSec),
    notes: notes ? String(notes).trim() : '',
    recordedAt: recordedAt || new Date().toISOString(),
  };

  const db = loadDb();
  db.vitals.push(entry);
  saveDb(db);
  return res.status(201).json({ vital: entry });
});

router.delete('/:id', (req, res) => {
  const db = loadDb();
  const before = db.vitals.length;
  db.vitals = db.vitals.filter(
    (v) => !(v.id === req.params.id && v.userId === req.targetUserId)
  );
  if (db.vitals.length === before) {
    return res.status(404).json({ error: 'Vital reading not found' });
  }
  saveDb(db);
  return res.json({ deleted: true });
});

module.exports = router;

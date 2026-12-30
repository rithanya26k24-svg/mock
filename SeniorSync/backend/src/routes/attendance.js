const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { loadDb, saveDb } = require('../db/store');
const { todayDateKey } = require('../db/seed');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

function buildAttendanceSummary(records) {
  const total = records.length;
  const present = records.filter((r) => r.status === 'present').length;
  const rate = total === 0 ? 100 : Math.round((present / total) * 100);
  return { total, present, rate };
}

router.get('/', (req, res) => {
  const db = loadDb();
  const list = Array.isArray(db.attendance) ? db.attendance : [];
  const records = list
    .filter((r) => r.userId === req.targetUserId)
    .sort((a, b) => new Date(b.recordedAt) - new Date(a.recordedAt));

  return res.json({
    records,
    summary: buildAttendanceSummary(records),
    today: todayDateKey(),
  });
});

router.post('/', (req, res) => {
  const { eventTitle, status, note, date } = req.body || {};
  const allowed = ['present', 'absent', 'excused'];
  const normalizedStatus = allowed.includes(status) ? status : 'present';
  const dateKey = date || todayDateKey();
  const title = eventTitle
    ? String(eventTitle).trim()
    : 'Daily Wellness Check-In';

  const db = loadDb();
  if (!Array.isArray(db.attendance)) db.attendance = [];

  const existing = db.attendance.find(
    (r) =>
      r.userId === req.targetUserId &&
      r.date === dateKey &&
      r.eventTitle.toLowerCase() === title.toLowerCase()
  );

  let record;
  if (existing) {
    existing.status = normalizedStatus;
    existing.note = note !== undefined ? String(note).trim() : existing.note;
    existing.recordedAt = new Date().toISOString();
    record = existing;
  } else {
    record = {
      id: uuidv4(),
      userId: req.targetUserId,
      eventTitle: title,
      date: dateKey,
      status: normalizedStatus,
      note: note ? String(note).trim() : '',
      recordedAt: new Date().toISOString(),
    };
    db.attendance.push(record);
  }

  saveDb(db);
  const userRecords = db.attendance.filter((r) => r.userId === req.targetUserId);
  return res.status(201).json({
    record,
    summary: buildAttendanceSummary(userRecords),
  });
});

module.exports = router;

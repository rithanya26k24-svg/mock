const express = require('express');
const { Attendance, normalizeStatus } = require('../models/Attendance');
const { Event } = require('../models/Event');
const { isMongoConnected } = require('../db/mongo');
const { authRequired } = require('../middleware/auth');
const { notifyAllAdmins } = require('../services/notify');
const { todayDateKey } = require('../db/seed');

const router = express.Router();
router.use(authRequired);

function toSafe(doc) {
  return doc && typeof doc.toSafeObject === 'function' ? doc.toSafeObject() : doc;
}

function buildSummary(records) {
  const total = records.length;
  const going = records.filter((r) => r.status === 'going').length;
  const maybe = records.filter((r) => r.status === 'maybe').length;
  const notGoing = records.filter((r) => r.status === 'not_going').length;
  const rate = total === 0 ? 100 : Math.round((going / total) * 100);
  return { total, going, present: going, maybe, notGoing, rate };
}

/**
 * GET /api/attendance
 * Returns the authenticated user's attendance history from MongoDB.
 */
router.get('/', async (req, res) => {
  if (!isMongoConnected()) {
    return res.status(503).json({ error: 'Database unavailable.' });
  }
  try {
    const raw = await Attendance.find({});
    const records = raw
      .map(toSafe)
      .filter((r) => r.userId === req.user.id)
      .sort((a, b) => new Date(b.recordedAt || 0) - new Date(a.recordedAt || 0));

    return res.json({
      records,
      summary: buildSummary(records),
      today: todayDateKey(),
    });
  } catch (err) {
    console.error('List attendance error:', err);
    return res.status(500).json({ error: 'Could not load attendance history.' });
  }
});

/**
 * POST /api/attendance
 * Submit or update attendance response ('going' | 'not_going' | 'maybe').
 * Strictly prevents duplicate registrations for the same user + eventId.
 */
router.post('/', async (req, res) => {
  if (!isMongoConnected()) {
    return res.status(503).json({ error: 'Database unavailable.' });
  }
  try {
    const { eventId, eventTitle, venue, status, note, date } = req.body || {};
    const normalizedStatus = normalizeStatus(status);
    const dateKey = date || todayDateKey();

    let resolvedTitle = eventTitle
      ? String(eventTitle).trim()
      : 'Daily Wellness Check-In';
    let resolvedVenue = venue ? String(venue).trim() : '';
    let resolvedEventDate = null;

    const allRaw = await Attendance.find({});
    const allSafe = allRaw.map(toSafe);

    if (eventId) {
      const evDoc = await Event.findById(eventId);
      if (!evDoc) {
        return res.status(404).json({ error: 'Event not found.' });
      }
      const ev = toSafe(evDoc);
      resolvedTitle = ev.title;
      resolvedVenue = ev.venue || resolvedVenue;
      resolvedEventDate = ev.dateTime ? new Date(ev.dateTime) : null;

      // Capacity check: prevent overbooking when selecting 'going'.
      const existingForUser = allRaw.find(
        (r) => r.userId === req.user.id && r.eventId === String(eventId)
      );
      const alreadyGoing =
        existingForUser && normalizeStatus(existingForUser.status) === 'going';

      if (normalizedStatus === 'going' && !alreadyGoing) {
        const currentGoing = allSafe.filter(
          (r) =>
            r.eventId === String(eventId) && normalizeStatus(r.status) === 'going'
        ).length;
        if (currentGoing >= (ev.capacity ?? 50)) {
          return res.status(409).json({
            error: 'This event has reached full capacity.',
          });
        }
      }
    }

    // Upsert to strictly prevent duplicate attendance registrations.
    const existingDoc = eventId
      ? allRaw.find(
          (r) => r.userId === req.user.id && r.eventId === String(eventId)
        )
      : allRaw.find(
          (r) =>
            r.userId === req.user.id &&
            !r.eventId &&
            r.date === dateKey &&
            r.eventTitle.toLowerCase() === resolvedTitle.toLowerCase()
        );

    let savedDoc;
    const isNew = !existingDoc;
    if (existingDoc) {
      existingDoc.status = normalizedStatus;
      existingDoc.eventTitle = resolvedTitle;
      existingDoc.venue = resolvedVenue;
      if (resolvedEventDate) existingDoc.eventDate = resolvedEventDate;
      if (note !== undefined) existingDoc.note = String(note).trim();
      await existingDoc.save();
      savedDoc = existingDoc;
    } else {
      savedDoc = await Attendance.create({
        userId: req.user.id,
        userName: req.user.name,
        eventId: eventId ? String(eventId) : null,
        eventTitle: resolvedTitle,
        eventDate: resolvedEventDate,
        venue: resolvedVenue,
        date: dateKey,
        status: normalizedStatus,
        note: note ? String(note).trim() : '',
      });
    }

    // Notify administrators about new/updated event attendance responses.
    const readable =
      normalizedStatus === 'going'
        ? 'Going'
        : normalizedStatus === 'maybe'
          ? 'Maybe'
          : 'Not Going';
    await notifyAllAdmins({
      type: 'attendance',
      title: isNew ? 'New Event RSVP' : 'RSVP Updated',
      message: `${req.user.name} responded "${readable}" for ${resolvedTitle}.`,
      eventId: eventId ? String(eventId) : null,
    });

    const refreshed = (await Attendance.find({}))
      .map(toSafe)
      .filter((r) => r.userId === req.user.id);

    return res.status(isNew ? 201 : 200).json({
      record: toSafe(savedDoc),
      updated: !isNew,
      summary: buildSummary(refreshed),
    });
  } catch (err) {
    if (err && err.code === 11000) {
      return res
        .status(409)
        .json({ error: 'Duplicate attendance registration prevented.' });
    }
    console.error('Submit attendance error:', err);
    return res.status(500).json({ error: 'Could not save attendance response.' });
  }
});

module.exports = router;

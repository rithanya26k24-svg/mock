const express = require('express');
const { Event } = require('../models/Event');
const { Attendance, normalizeStatus } = require('../models/Attendance');
const { isMongoConnected } = require('../db/mongo');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

function toSafe(doc) {
  return doc && typeof doc.toSafeObject === 'function' ? doc.toSafeObject() : doc;
}

function enrichEvent(eventObj, allAttendance, userId) {
  const rows = allAttendance.filter((a) => a.eventId === eventObj.id);
  const goingCount = rows.filter(
    (a) => normalizeStatus(a.status) === 'going'
  ).length;
  const maybeCount = rows.filter(
    (a) => normalizeStatus(a.status) === 'maybe'
  ).length;
  const notGoingCount = rows.filter(
    (a) => normalizeStatus(a.status) === 'not_going'
  ).length;
  const capacity = eventObj.capacity ?? 50;
  const availableSpots = Math.max(0, capacity - goingCount);
  const mine = rows.find((a) => a.userId === userId);
  return {
    ...eventObj,
    goingCount,
    maybeCount,
    notGoingCount,
    registeredCount: goingCount,
    availableSpots,
    isFull: availableSpots === 0,
    myResponse: mine ? normalizeStatus(mine.status) : null,
  };
}

/**
 * GET /api/events?q=&filter=all|upcoming|available|past&date=YYYY-MM-DD
 * Returns published events enriched with live registration counts & user's RSVP.
 */
router.get('/', async (req, res) => {
  if (!isMongoConnected()) {
    return res.status(503).json({ error: 'Database unavailable.' });
  }
  try {
    const q = String(req.query.q || '').trim().toLowerCase();
    const filter = String(req.query.filter || 'all').toLowerCase();
    const dateFilter = String(req.query.date || '').trim();
    const now = new Date();

    const [eventsRaw, attendanceRaw] = await Promise.all([
      Event.find({}),
      Attendance.find({}),
    ]);

    const attendance = attendanceRaw.map(toSafe);
    let events = eventsRaw
      .map(toSafe)
      .filter((e) => e.published !== false)
      .map((e) => enrichEvent(e, attendance, req.user.id));

    if (q) {
      events = events.filter(
        (e) =>
          e.title.toLowerCase().includes(q) ||
          e.description.toLowerCase().includes(q) ||
          e.venue.toLowerCase().includes(q) ||
          e.specialty.toLowerCase().includes(q)
      );
    }
    if (dateFilter) {
      events = events.filter(
        (e) => e.dateTime && e.dateTime.slice(0, 10) === dateFilter
      );
    }
    if (filter === 'upcoming') {
      events = events.filter(
        (e) => !e.completed && new Date(e.dateTime) >= now
      );
    } else if (filter === 'available') {
      events = events.filter((e) => !e.completed && e.availableSpots > 0);
    } else if (filter === 'past') {
      events = events.filter(
        (e) => e.completed || new Date(e.dateTime) < now
      );
    }

    events.sort((a, b) => new Date(a.dateTime || 0) - new Date(b.dateTime || 0));
    return res.json({ events });
  } catch (err) {
    console.error('List published events error:', err);
    return res.status(500).json({ error: 'Could not load events.' });
  }
});

/**
 * GET /api/events/:id
 * Returns full event details enriched with venue, capacity, available spots & user's RSVP.
 */
router.get('/:id', async (req, res) => {
  if (!isMongoConnected()) {
    return res.status(503).json({ error: 'Database unavailable.' });
  }
  try {
    const [ev, attendanceRaw] = await Promise.all([
      Event.findById(req.params.id),
      Attendance.find({}),
    ]);
    if (!ev) {
      return res.status(404).json({ error: 'Event not found.' });
    }
    const safe = toSafe(ev);
    if (!safe.published && req.user.role !== 'admin') {
      return res.status(404).json({ error: 'Event not found.' });
    }
    const enriched = enrichEvent(
      safe,
      attendanceRaw.map(toSafe),
      req.user.id
    );
    return res.json({ event: enriched });
  } catch (err) {
    console.error('Get event error:', err);
    return res.status(500).json({ error: 'Could not load event.' });
  }
});

module.exports = router;

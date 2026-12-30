const express = require('express');
const { Event } = require('../models/Event');
const { isMongoConnected } = require('../db/mongo');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

function toSafe(doc) {
  return doc && typeof doc.toSafeObject === 'function' ? doc.toSafeObject() : doc;
}

/**
 * GET /api/events
 * Returns all published events from MongoDB to all registered users.
 */
router.get('/', async (_req, res) => {
  if (!isMongoConnected()) {
    return res.status(503).json({ error: 'Database unavailable.' });
  }
  try {
    const events = await Event.find({});
    const visible = events
      .map(toSafe)
      .filter((e) => e.published !== false)
      .sort((a, b) => new Date(a.dateTime || 0) - new Date(b.dateTime || 0));
    return res.json({ events: visible });
  } catch (err) {
    console.error('List published events error:', err);
    return res.status(500).json({ error: 'Could not load events.' });
  }
});

/**
 * GET /api/events/:id
 * Returns a single published event (or any event if requester is an admin).
 */
router.get('/:id', async (req, res) => {
  if (!isMongoConnected()) {
    return res.status(503).json({ error: 'Database unavailable.' });
  }
  try {
    const ev = await Event.findById(req.params.id);
    if (!ev) {
      return res.status(404).json({ error: 'Event not found.' });
    }
    const safe = toSafe(ev);
    if (!safe.published && req.user.role !== 'admin') {
      return res.status(404).json({ error: 'Event not found.' });
    }
    return res.json({ event: safe });
  } catch (err) {
    console.error('Get event error:', err);
    return res.status(500).json({ error: 'Could not load event.' });
  }
});

module.exports = router;

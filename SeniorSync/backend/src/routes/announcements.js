const express = require('express');
const { Announcement } = require('../models/Announcement');
const { isMongoConnected } = require('../db/mongo');
const { authRequired, requireAdmin } = require('../middleware/auth');
const { notifyAllActiveUsers } = require('../services/notify');

const router = express.Router();
router.use(authRequired);

function toSafe(doc) {
  return doc && typeof doc.toSafeObject === 'function' ? doc.toSafeObject() : doc;
}

router.get('/', async (req, res) => {
  if (!isMongoConnected()) {
    return res.status(503).json({ error: 'Database unavailable.' });
  }
  try {
    const q = String(req.query.q || '').trim().toLowerCase();
    const priority = String(req.query.priority || 'all').toLowerCase();
    const raw = await Announcement.find({});
    let items = raw.map(toSafe);

    if (req.user.role !== 'admin') {
      items = items.filter((a) => a.published !== false);
    }
    if (priority === 'important' || priority === 'info') {
      items = items.filter((a) => a.priority === priority);
    }
    if (q) {
      items = items.filter(
        (a) =>
          a.title.toLowerCase().includes(q) ||
          a.message.toLowerCase().includes(q) ||
          a.category.toLowerCase().includes(q)
      );
    }

    items.sort((a, b) => {
      if (Boolean(b.pinned) !== Boolean(a.pinned)) {
        return Number(Boolean(b.pinned)) - Number(Boolean(a.pinned));
      }
      return new Date(b.date || b.createdAt) - new Date(a.date || a.createdAt);
    });

    return res.json({ announcements: items });
  } catch (err) {
    console.error('List announcements error:', err);
    return res.status(500).json({ error: 'Could not load announcements.' });
  }
});

router.post('/', requireAdmin, async (req, res) => {
  try {
    const { title, message, category, priority, pinned, published, date } =
      req.body || {};
    if (!title || !message) {
      return res.status(400).json({ error: 'Title and message are required.' });
    }
    const created = await Announcement.create({
      title: String(title).trim(),
      message: String(message).trim(),
      category: category ? String(category).trim() : 'General',
      priority: priority === 'important' ? 'important' : 'info',
      pinned: Boolean(pinned),
      published: published !== false,
      date: date ? new Date(date) : new Date(),
      author: req.user.name,
      createdBy: req.user.id,
    });
    const safe = toSafe(created);
    if (safe.published) {
      await notifyAllActiveUsers({
        type: 'announcement',
        title: `Announcement: ${safe.title}`,
        message: safe.message.slice(0, 140),
      });
    }
    return res.status(201).json({ announcement: safe });
  } catch (err) {
    if (err && err.name === 'ValidationError') {
      return res.status(400).json({ error: err.message });
    }
    console.error('Create announcement error:', err);
    return res.status(500).json({ error: 'Could not create announcement.' });
  }
});

async function updateAnnouncement(req, res) {
  try {
    const item = await Announcement.findById(req.params.id);
    if (!item) {
      return res.status(404).json({ error: 'Announcement not found.' });
    }
    const { title, message, category, priority, pinned, published, date } =
      req.body || {};
    if (title !== undefined) item.title = String(title).trim();
    if (message !== undefined) item.message = String(message).trim();
    if (category !== undefined) item.category = String(category).trim();
    if (priority !== undefined) {
      item.priority = priority === 'important' ? 'important' : 'info';
    }
    if (pinned !== undefined) item.pinned = Boolean(pinned);
    if (published !== undefined) item.published = Boolean(published);
    if (date !== undefined) item.date = new Date(date);
    await item.save();
    return res.json({ announcement: toSafe(item) });
  } catch (err) {
    console.error('Update announcement error:', err);
    return res.status(500).json({ error: 'Could not update announcement.' });
  }
}

router.put('/:id', requireAdmin, updateAnnouncement);
router.patch('/:id', requireAdmin, updateAnnouncement);

router.delete('/:id', requireAdmin, async (req, res) => {
  try {
    const deleted = await Announcement.findByIdAndDelete(req.params.id);
    if (!deleted) {
      return res.status(404).json({ error: 'Announcement not found.' });
    }
    return res.json({ deleted: true, id: req.params.id });
  } catch (err) {
    console.error('Delete announcement error:', err);
    return res.status(500).json({ error: 'Could not delete announcement.' });
  }
});

module.exports = router;

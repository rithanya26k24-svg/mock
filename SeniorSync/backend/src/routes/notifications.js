const express = require('express');
const { Notification } = require('../models/Notification');
const { isMongoConnected } = require('../db/mongo');
const { authRequired } = require('../middleware/auth');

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
    const filter = String(req.query.filter || 'all').toLowerCase();
    const raw = await Notification.find({});
    let items = raw
      .map(toSafe)
      .filter((n) => n.userId === req.user.id);

    const unreadCount = items.filter((n) => !n.read).length;
    if (filter === 'unread') {
      items = items.filter((n) => !n.read);
    } else if (filter === 'read') {
      items = items.filter((n) => n.read);
    }
    items.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

    return res.json({ notifications: items, unreadCount });
  } catch (err) {
    console.error('List notifications error:', err);
    return res.status(500).json({ error: 'Could not load notifications.' });
  }
});

router.patch('/:id/read', async (req, res) => {
  try {
    const item = await Notification.findById(req.params.id);
    if (!item || item.userId !== req.user.id) {
      return res.status(404).json({ error: 'Notification not found.' });
    }
    item.read = req.body && req.body.read !== undefined ? Boolean(req.body.read) : true;
    await item.save();
    return res.json({ notification: toSafe(item) });
  } catch (err) {
    console.error('Mark notification read error:', err);
    return res.status(500).json({ error: 'Could not update notification.' });
  }
});

router.post('/read-all', async (req, res) => {
  try {
    const raw = await Notification.find({});
    let updated = 0;
    for (const item of raw) {
      if (item.userId === req.user.id && !item.read) {
        item.read = true;
        await item.save();
        updated += 1;
      }
    }
    return res.json({ updated });
  } catch (err) {
    console.error('Mark all notifications read error:', err);
    return res.status(500).json({ error: 'Could not update notifications.' });
  }
});

module.exports = router;

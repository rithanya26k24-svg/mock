const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { loadDb, saveDb } = require('../db/store');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

router.get('/', (req, res) => {
  const db = loadDb();
  const items = db.contacts
    .filter((c) => c.userId === req.targetUserId)
    .sort((a, b) => Number(Boolean(b.isPrimary)) - Number(Boolean(a.isPrimary)));
  return res.json({ contacts: items });
});

router.post('/', (req, res) => {
  const { name, relationship, phone, isPrimary, isEmergency } = req.body || {};
  if (!name || !phone) {
    return res.status(400).json({ error: 'Name and phone are required' });
  }
  const db = loadDb();
  if (isPrimary) {
    db.contacts.forEach((c) => {
      if (c.userId === req.targetUserId) c.isPrimary = false;
    });
  }
  const contact = {
    id: uuidv4(),
    userId: req.targetUserId,
    name: String(name).trim(),
    relationship: relationship ? String(relationship).trim() : 'Family Member',
    phone: String(phone).trim(),
    isPrimary: Boolean(isPrimary),
    isEmergency: isEmergency !== false,
    lastNotifiedAt: null,
  };
  db.contacts.push(contact);
  saveDb(db);
  return res.status(201).json({ contact });
});

router.delete('/:id', (req, res) => {
  const db = loadDb();
  const before = db.contacts.length;
  db.contacts = db.contacts.filter(
    (c) => !(c.id === req.params.id && c.userId === req.targetUserId)
  );
  if (db.contacts.length === before) {
    return res.status(404).json({ error: 'Contact not found' });
  }
  saveDb(db);
  return res.json({ deleted: true });
});

module.exports = router;

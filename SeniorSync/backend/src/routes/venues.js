const express = require('express');
const { Venue } = require('../models/Venue');
const { isMongoConnected } = require('../db/mongo');
const { authRequired, requireAdmin } = require('../middleware/auth');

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
    const raw = await Venue.find({});
    let venues = raw.map(toSafe);
    if (q) {
      venues = venues.filter(
        (v) =>
          v.name.toLowerCase().includes(q) ||
          v.address.toLowerCase().includes(q) ||
          v.city.toLowerCase().includes(q)
      );
    }
    venues.sort((a, b) => a.name.localeCompare(b.name));
    return res.json({ venues });
  } catch (err) {
    console.error('List venues error:', err);
    return res.status(500).json({ error: 'Could not load venues.' });
  }
});

router.post('/', requireAdmin, async (req, res) => {
  try {
    const { name, address, city, notes, capacity, latitude, longitude, mapUrl } =
      req.body || {};
    if (!name || !address) {
      return res
        .status(400)
        .json({ error: 'Venue name and address are required.' });
    }
    const created = await Venue.create({
      name: String(name).trim(),
      address: String(address).trim(),
      city: city ? String(city).trim() : '',
      notes: notes ? String(notes).trim() : '',
      capacity:
        capacity !== undefined && capacity !== '' ? Number(capacity) : 50,
      latitude:
        latitude !== undefined && latitude !== null && latitude !== ''
          ? Number(latitude)
          : null,
      longitude:
        longitude !== undefined && longitude !== null && longitude !== ''
          ? Number(longitude)
          : null,
      mapUrl: mapUrl ? String(mapUrl).trim() : '',
      createdBy: req.user.id,
    });
    return res.status(201).json({ venue: toSafe(created) });
  } catch (err) {
    if (err && err.name === 'ValidationError') {
      return res.status(400).json({ error: err.message });
    }
    console.error('Create venue error:', err);
    return res.status(500).json({ error: 'Could not create venue.' });
  }
});

async function updateVenue(req, res) {
  try {
    const venue = await Venue.findById(req.params.id);
    if (!venue) {
      return res.status(404).json({ error: 'Venue not found.' });
    }
    const { name, address, city, notes, capacity, latitude, longitude, mapUrl } =
      req.body || {};
    if (name !== undefined) venue.name = String(name).trim();
    if (address !== undefined) venue.address = String(address).trim();
    if (city !== undefined) venue.city = String(city).trim();
    if (notes !== undefined) venue.notes = String(notes).trim();
    if (capacity !== undefined && capacity !== '') {
      venue.capacity = Number(capacity);
    }
    if (latitude !== undefined) {
      venue.latitude = latitude === null || latitude === '' ? null : Number(latitude);
    }
    if (longitude !== undefined) {
      venue.longitude =
        longitude === null || longitude === '' ? null : Number(longitude);
    }
    if (mapUrl !== undefined) venue.mapUrl = String(mapUrl).trim();
    await venue.save();
    return res.json({ venue: toSafe(venue) });
  } catch (err) {
    console.error('Update venue error:', err);
    return res.status(500).json({ error: 'Could not update venue.' });
  }
}

router.put('/:id', requireAdmin, updateVenue);
router.patch('/:id', requireAdmin, updateVenue);

router.delete('/:id', requireAdmin, async (req, res) => {
  try {
    const deleted = await Venue.findByIdAndDelete(req.params.id);
    if (!deleted) {
      return res.status(404).json({ error: 'Venue not found.' });
    }
    return res.json({ deleted: true, id: req.params.id });
  } catch (err) {
    console.error('Delete venue error:', err);
    return res.status(500).json({ error: 'Could not delete venue.' });
  }
});

module.exports = router;

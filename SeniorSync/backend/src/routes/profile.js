const express = require('express');
const { User, EMAIL_REGEX } = require('../models/User');
const { authRequired } = require('../middleware/auth');

const router = express.Router();
router.use(authRequired);

const STRING_FIELDS = [
  'phone',
  'bloodType',
  'address',
  'bio',
  'emergencyContactName',
  'emergencyContactPhone',
  'medicalNotes',
];

/**
 * GET /api/profile
 * Returns the authenticated user's profile directly from MongoDB.
 */
router.get('/', async (req, res) => {
  try {
    const userDoc = await User.findById(req.user.id);
    if (!userDoc) {
      return res.status(404).json({ error: 'Profile not found.' });
    }
    return res.json({ user: userDoc.toSafeObject() });
  } catch (err) {
    console.error('Get profile error:', err);
    return res.status(500).json({ error: 'Could not load profile.' });
  }
});

async function updateOwnProfile(req, res) {
  try {
    const userDoc = await User.findById(req.user.id);
    if (!userDoc) {
      return res.status(404).json({ error: 'Profile not found.' });
    }

    const body = req.body || {};

    if (body.name !== undefined) {
      const cleanName = String(body.name).trim();
      if (cleanName.length < 2) {
        return res
          .status(400)
          .json({ error: 'Name must be at least 2 characters.' });
      }
      userDoc.name = cleanName;
    }

    if (body.email !== undefined) {
      const cleanEmail = String(body.email).trim().toLowerCase();
      if (!EMAIL_REGEX.test(cleanEmail)) {
        return res
          .status(400)
          .json({ error: 'Please provide a valid email address.' });
      }
      if (cleanEmail !== userDoc.email) {
        const existing = await User.findOne({ email: cleanEmail });
        if (existing && existing._id.toString() !== userDoc._id.toString()) {
          return res
            .status(409)
            .json({ error: 'That email address is already in use.' });
        }
        userDoc.email = cleanEmail;
      }
    }

    if (body.age !== undefined) {
      if (body.age === null || body.age === '') {
        userDoc.age = null;
      } else {
        const parsedAge = Number(body.age);
        if (Number.isNaN(parsedAge) || parsedAge < 1 || parsedAge > 130) {
          return res
            .status(400)
            .json({ error: 'Age must be between 1 and 130.' });
        }
        userDoc.age = parsedAge;
      }
    }

    for (const field of STRING_FIELDS) {
      if (body[field] !== undefined) {
        userDoc[field] = String(body[field] ?? '').trim();
      }
    }

    // Security: never allow self-modification of role or passwordHash here.
    await userDoc.save();
    return res.json({ user: userDoc.toSafeObject() });
  } catch (err) {
    if (err && err.code === 11000) {
      return res
        .status(409)
        .json({ error: 'That email address is already in use.' });
    }
    if (err && err.name === 'ValidationError') {
      const firstErr = Object.values(err.errors)[0];
      return res
        .status(400)
        .json({ error: firstErr ? firstErr.message : 'Invalid profile data.' });
    }
    console.error('Update profile error:', err);
    return res.status(500).json({ error: 'Could not update profile.' });
  }
}

router.put('/', updateOwnProfile);
router.patch('/', updateOwnProfile);

module.exports = router;

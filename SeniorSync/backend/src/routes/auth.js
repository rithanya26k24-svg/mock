const express = require('express');
const jwt = require('jsonwebtoken');
const config = require('../config');
const { User, EMAIL_REGEX } = require('../models/User');
const { isMongoConnected } = require('../db/mongo');
const { authRequired } = require('../middleware/auth');

const router = express.Router();

function issueToken(userDoc) {
  return jwt.sign(
    {
      userId: userDoc._id.toString(),
      email: userDoc.email,
      role: userDoc.role,
    },
    config.jwtSecret,
    { expiresIn: config.jwtExpiresIn }
  );
}

function ensureDb(res) {
  if (!isMongoConnected()) {
    res.status(503).json({
      error:
        'Database unavailable. Please ensure MongoDB is running and check MONGODB_URI.',
    });
    return false;
  }
  return true;
}

/**
 * POST /api/auth/register
 * Creates a new user in MongoDB with a bcrypt-hashed password and returns a JWT session.
 */
router.post('/register', async (req, res) => {
  if (!ensureDb(res)) return;

  try {
    const { name, email, password, phone, age, bloodType, medicalNotes } =
      req.body || {};

    const cleanName = typeof name === 'string' ? name.trim() : '';
    const cleanEmail =
      typeof email === 'string' ? email.trim().toLowerCase() : '';
    const rawPassword = typeof password === 'string' ? password : '';

    if (cleanName.length < 2) {
      return res
        .status(400)
        .json({ error: 'Please enter your full name (at least 2 characters).' });
    }
    if (!EMAIL_REGEX.test(cleanEmail)) {
      return res
        .status(400)
        .json({ error: 'Please enter a valid email address.' });
    }
    if (rawPassword.length < 8) {
      return res
        .status(400)
        .json({ error: 'Password must be at least 8 characters long.' });
    }

    const existing = await User.findOne({ email: cleanEmail });
    if (existing) {
      return res
        .status(409)
        .json({ error: 'An account with this email already exists.' });
    }

    const passwordHash = await User.hashPassword(rawPassword);

    // Public self-registration ALWAYS assigns the standard 'user' role.
    // Admin privileges can only be granted by an existing administrator.
    const newUser = await User.create({
      name: cleanName,
      email: cleanEmail,
      passwordHash,
      role: 'user',
      phone: typeof phone === 'string' ? phone.trim() : '',
      age: age !== undefined && age !== null && age !== '' ? Number(age) : null,
      bloodType: typeof bloodType === 'string' ? bloodType.trim() : '',
      medicalNotes: typeof medicalNotes === 'string' ? medicalNotes.trim() : '',
    });

    const token = issueToken(newUser);
    return res.status(201).json({
      token,
      expiresIn: config.jwtExpiresIn,
      user: newUser.toSafeObject(),
    });
  } catch (err) {
    if (err && err.code === 11000) {
      return res
        .status(409)
        .json({ error: 'An account with this email already exists.' });
    }
    if (err && err.name === 'ValidationError') {
      const firstError = Object.values(err.errors)[0];
      return res
        .status(400)
        .json({ error: firstError ? firstError.message : 'Invalid input.' });
    }
    console.error('Register error:', err);
    return res.status(500).json({ error: 'Could not create account.' });
  }
});

/**
 * POST /api/auth/login
 * Verifies user credentials against MongoDB bcrypt hash and returns a JWT session.
 */
router.post('/login', async (req, res) => {
  if (!ensureDb(res)) return;

  try {
    const { email, password } = req.body || {};
    const cleanEmail =
      typeof email === 'string' ? email.trim().toLowerCase() : '';
    const rawPassword = typeof password === 'string' ? password : '';

    if (!cleanEmail || !rawPassword) {
      return res
        .status(400)
        .json({ error: 'Email and password are required.' });
    }

    const userDoc = await User.findOne({ email: cleanEmail }).select(
      '+passwordHash'
    );
    if (!userDoc) {
      return res.status(401).json({ error: 'Invalid email or password.' });
    }

    const isMatch = await userDoc.comparePassword(rawPassword);
    if (!isMatch) {
      return res.status(401).json({ error: 'Invalid email or password.' });
    }
    if (userDoc.active === false) {
      return res.status(403).json({
        error:
          'Your account has been deactivated. Please contact an administrator.',
      });
    }

    const token = issueToken(userDoc);
    return res.json({
      token,
      expiresIn: config.jwtExpiresIn,
      user: userDoc.toSafeObject(),
    });
  } catch (err) {
    console.error('Login error:', err);
    return res.status(500).json({ error: 'Could not sign in.' });
  }
});

/**
 * GET /api/auth/me
 * Returns the currently authenticated user profile from MongoDB.
 */
router.get('/me', authRequired, (req, res) => {
  return res.json({ user: req.user });
});

/**
 * POST /api/auth/logout
 * Confirms logout for JWT-authenticated clients.
 */
router.post('/logout', authRequired, (_req, res) => {
  return res.json({ loggedOut: true });
});

module.exports = router;

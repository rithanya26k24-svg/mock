const jwt = require('jsonwebtoken');
const config = require('../config');
const { loadDb } = require('../db/store');

function authRequired(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7).trim() : null;
  if (!token) {
    return res.status(401).json({ error: 'Authentication required' });
  }
  try {
    const payload = jwt.verify(token, config.jwtSecret);
    const db = loadDb();
    const user = db.users.find((u) => u.id === payload.userId);
    if (!user) {
      return res.status(401).json({ error: 'Account no longer exists' });
    }
    req.user = user;
    // Caregivers view and manage the linked senior's profile data.
    req.targetUserId =
      user.role === 'caregiver' && user.linkedSeniorId
        ? user.linkedSeniorId
        : user.id;
    return next();
  } catch (_) {
    return res.status(401).json({ error: 'Invalid or expired token' });
  }
}

function sanitizeUser(user) {
  const { passwordHash, ...safe } = user;
  return safe;
}

module.exports = { authRequired, sanitizeUser };

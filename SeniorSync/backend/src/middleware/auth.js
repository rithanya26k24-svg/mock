const jwt = require('jsonwebtoken');
const config = require('../config');
const { User } = require('../models/User');
const { isMongoConnected } = require('../db/mongo');

async function authRequired(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7).trim() : null;
  if (!token) {
    return res.status(401).json({ error: 'Authentication required' });
  }

  let payload;
  try {
    payload = jwt.verify(token, config.jwtSecret);
  } catch (err) {
    const message =
      err && err.name === 'TokenExpiredError'
        ? 'Session expired. Please sign in again.'
        : 'Invalid authentication token';
    return res.status(401).json({ error: message });
  }

  if (!isMongoConnected()) {
    return res.status(503).json({
      error: 'Database unavailable. Ensure MongoDB is running and try again.',
    });
  }

  try {
    const userDoc = await User.findById(payload.userId);
    if (!userDoc) {
      return res.status(401).json({ error: 'Account no longer exists' });
    }
    const safeUser = userDoc.toSafeObject();
    req.user = safeUser;
    req.targetUserId =
      safeUser.role === 'caregiver' && safeUser.linkedSeniorId
        ? safeUser.linkedSeniorId
        : safeUser.id;
    return next();
  } catch (_) {
    return res.status(401).json({ error: 'Invalid authentication token' });
  }
}

module.exports = { authRequired };

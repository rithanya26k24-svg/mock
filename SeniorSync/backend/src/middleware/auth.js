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
    if (safeUser.active === false) {
      return res.status(403).json({
        error: 'Your account has been deactivated. Please contact an administrator.',
      });
    }
    req.user = safeUser;
    req.targetUserId = safeUser.linkedSeniorId || safeUser.id;
    return next();
  } catch (_) {
    return res.status(401).json({ error: 'Invalid authentication token' });
  }
}

/**
 * Role-based access control middleware.
 * Checks the live user role loaded from MongoDB (never trusts stale client claims).
 */
function requireRole(...allowedRoles) {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Authentication required' });
    }
    if (!allowedRoles.includes(req.user.role)) {
      return res.status(403).json({
        error: `Forbidden: requires role ${allowedRoles.join(' or ')}.`,
      });
    }
    return next();
  };
}

const requireAdmin = requireRole('admin');

module.exports = { authRequired, requireRole, requireAdmin };

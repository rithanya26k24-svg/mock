const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const config = require('../config');
const { loadDb, saveDb } = require('../db/store');
const { authRequired, sanitizeUser } = require('../middleware/auth');

const router = express.Router();

function issueToken(user) {
  return jwt.sign(
    { userId: user.id, role: user.role },
    config.jwtSecret,
    { expiresIn: '30d' }
  );
}

router.post('/register', async (req, res) => {
  const { name, email, password, role, phone, age, bloodType, medicalNotes } =
    req.body || {};

  if (!name || !email || !password) {
    return res
      .status(400)
      .json({ error: 'Name, email, and password are required' });
  }
  if (String(password).length < 6) {
    return res
      .status(400)
      .json({ error: 'Password must be at least 6 characters' });
  }

  const normalizedEmail = String(email).trim().toLowerCase();
  const db = loadDb();
  if (db.users.some((u) => u.email.toLowerCase() === normalizedEmail)) {
    return res.status(409).json({ error: 'An account with this email already exists' });
  }

  const passwordHash = await bcrypt.hash(String(password), 10);
  const newUser = {
    id: uuidv4(),
    name: String(name).trim(),
    email: normalizedEmail,
    passwordHash,
    role: role === 'caregiver' ? 'caregiver' : 'senior',
    age: age ? Number(age) : null,
    phone: phone ? String(phone).trim() : '',
    bloodType: bloodType ? String(bloodType).trim() : '',
    medicalNotes: medicalNotes ? String(medicalNotes).trim() : '',
    createdAt: new Date().toISOString(),
  };

  db.users.push(newUser);
  saveDb(db);

  const token = issueToken(newUser);
  return res.status(201).json({
    token,
    user: sanitizeUser(newUser),
  });
});

router.post('/login', async (req, res) => {
  const { email, password } = req.body || {};
  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }

  const normalizedEmail = String(email).trim().toLowerCase();
  const db = loadDb();
  const user = db.users.find((u) => u.email.toLowerCase() === normalizedEmail);
  if (!user) {
    return res.status(401).json({ error: 'Invalid email or password' });
  }

  const ok = await bcrypt.compare(String(password), user.passwordHash);
  if (!ok) {
    return res.status(401).json({ error: 'Invalid email or password' });
  }

  const token = issueToken(user);
  return res.json({
    token,
    user: sanitizeUser(user),
  });
});

router.get('/me', authRequired, (req, res) => {
  return res.json({ user: sanitizeUser(req.user) });
});

module.exports = router;

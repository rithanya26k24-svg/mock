const assert = require('assert');
const http = require('http');
const fs = require('fs');
const path = require('path');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const mongoose = require('mongoose');

// Use isolated temp JSON store for domain routes.
const tempDbPath = path.join(__dirname, 'temp-test-db.json');
if (fs.existsSync(tempDbPath)) fs.unlinkSync(tempDbPath);
process.env.DATA_FILE = tempDbPath;

const config = require('../src/config');
const mongo = require('../src/db/mongo');
const { User } = require('../src/models/User');

// Stub MongoDB layer using an in-memory map backed by real Mongoose User validation & bcrypt.
const usersById = new Map();
const usersByEmail = new Map();

function makeDoc(data) {
  const doc = new User(data);
  doc.createdAt = doc.createdAt || new Date();
  doc.updatedAt = doc.updatedAt || new Date();
  return doc;
}

mongo.isMongoConnected = () => true;

User.findOne = (query) => {
  const email = query.email ? String(query.email).toLowerCase() : null;
  const found = email ? usersByEmail.get(email) || null : null;
  const chain = {
    select: async (_fields) => found,
    then: (resolve, reject) => Promise.resolve(found).then(resolve, reject),
  };
  return chain;
};

User.findById = async (id) => {
  return usersById.get(String(id)) || null;
};

User.create = async (data) => {
  const doc = makeDoc(data);
  await doc.validate(); // Run real Mongoose schema validation!
  if (usersByEmail.has(doc.email)) {
    const dup = new Error('Duplicate email');
    dup.code = 11000;
    throw dup;
  }
  usersById.set(doc._id.toString(), doc);
  usersByEmail.set(doc.email, doc);
  return doc;
};

const { createApp } = require('../src/server');

function request(server, method, urlPath, body, token) {
  return new Promise((resolve, reject) => {
    const addr = server.address();
    const payload = body ? JSON.stringify(body) : null;
    const req = http.request(
      {
        hostname: '127.0.0.1',
        port: addr.port,
        path: urlPath,
        method,
        headers: {
          'Content-Type': 'application/json',
          ...(payload ? { 'Content-Length': Buffer.byteLength(payload) } : {}),
          ...(token ? { Authorization: `Bearer ${token}` } : {}),
        },
      },
      (res) => {
        let data = '';
        res.on('data', (chunk) => (data += chunk));
        res.on('end', () => {
          try {
            resolve({ status: res.statusCode, body: JSON.parse(data || '{}') });
          } catch {
            resolve({ status: res.statusCode, body: data });
          }
        });
      }
    );
    req.on('error', reject);
    if (payload) req.write(payload);
    req.end();
  });
}

async function run() {
  const app = createApp();
  const server = app.listen(0);

  try {
    // 1. Health check reports MongoDB status
    const health = await request(server, 'GET', '/api/health');
    assert.strictEqual(health.status, 200);
    assert.strictEqual(health.body.status, 'ok');
    assert.strictEqual(health.body.database, 'connected');

    // 2. Register validation checks
    const badShort = await request(server, 'POST', '/api/auth/register', {
      name: 'Alice',
      email: 'alice@example.com',
      password: 'short',
    });
    assert.strictEqual(badShort.status, 400);

    const badEmail = await request(server, 'POST', '/api/auth/register', {
      name: 'Alice',
      email: 'not-an-email',
      password: 'StrongPassword123!',
    });
    assert.strictEqual(badEmail.status, 400);

    // 3. Successful registration with name, email, password
    const plainPwd = 'StrongPassword123!';
    const reg = await request(server, 'POST', '/api/auth/register', {
      name: 'Alice Johnson',
      email: 'Alice@Example.com',
      password: plainPwd,
    });
    assert.strictEqual(reg.status, 201);
    assert.ok(reg.body.token, 'JWT token must be issued');
    assert.strictEqual(reg.body.user.email, 'alice@example.com');
    assert.strictEqual(reg.body.user.name, 'Alice Johnson');
    assert.strictEqual(reg.body.user.passwordHash, undefined, 'passwordHash must never be exposed');

    // Verify stored password is a strong bcrypt hash (cost >= 12)
    const stored = usersByEmail.get('alice@example.com');
    assert.ok(stored.passwordHash.startsWith('$2'));
    assert.notStrictEqual(stored.passwordHash, plainPwd);
    assert.strictEqual(await bcrypt.compare(plainPwd, stored.passwordHash), true);
    assert.strictEqual(bcrypt.getRounds(stored.passwordHash), config.bcryptRounds);

    // Verify JWT payload
    const decoded = jwt.verify(reg.body.token, config.jwtSecret);
    assert.strictEqual(decoded.userId, stored._id.toString());
    assert.strictEqual(decoded.email, 'alice@example.com');

    // 4. Duplicate email rejected with 409
    const dup = await request(server, 'POST', '/api/auth/register', {
      name: 'Alice Clone',
      email: 'alice@example.com',
      password: 'AnotherPassword123!',
    });
    assert.strictEqual(dup.status, 409);

    // 5. Login fails with wrong password & succeeds with correct password
    const wrongLogin = await request(server, 'POST', '/api/auth/login', {
      email: 'alice@example.com',
      password: 'WrongPassword!',
    });
    assert.strictEqual(wrongLogin.status, 401);

    const login = await request(server, 'POST', '/api/auth/login', {
      email: 'alice@example.com',
      password: plainPwd,
    });
    assert.strictEqual(login.status, 200);
    assert.ok(login.body.token);
    const token = login.body.token;

    // 6. JWT-protected /api/auth/me & /api/auth/logout
    const noToken = await request(server, 'GET', '/api/auth/me');
    assert.strictEqual(noToken.status, 401);

    const badToken = await request(server, 'GET', '/api/auth/me', null, 'invalid.jwt.token');
    assert.strictEqual(badToken.status, 401);

    const me = await request(server, 'GET', '/api/auth/me', null, token);
    assert.strictEqual(me.status, 200);
    assert.strictEqual(me.body.user.email, 'alice@example.com');
    assert.strictEqual(me.body.user.passwordHash, undefined);

    const logout = await request(server, 'POST', '/api/auth/logout', {}, token);
    assert.strictEqual(logout.status, 200);
    assert.strictEqual(logout.body.loggedOut, true);

    // 7. Authenticated domain endpoints work with MongoDB-issued JWT
    const dash = await request(server, 'GET', '/api/dashboard', null, token);
    assert.strictEqual(dash.status, 200);
    assert.strictEqual(dash.body.senior.name, 'Alice Johnson');

    const medCreate = await request(
      server,
      'POST',
      '/api/medications',
      { name: 'Calcium', dosage: '600 mg', timeOfDay: 'Evening', scheduledTime: '19:00' },
      token
    );
    assert.strictEqual(medCreate.status, 201);
    const medToggle = await request(
      server,
      'POST',
      `/api/medications/${medCreate.body.medication.id}/toggle`,
      {},
      token
    );
    assert.strictEqual(medToggle.status, 200);
    assert.strictEqual(medToggle.body.medication.takenToday, true);

    console.log('ALL BACKEND MONGODB AUTH & API TESTS PASSED');
  } finally {
    server.close();
    if (fs.existsSync(tempDbPath)) fs.unlinkSync(tempDbPath);
    if (mongoose.connection.readyState !== 0) {
      await mongoose.disconnect();
    }
  }
}

run().catch((err) => {
  console.error('TEST FAILED:', err);
  process.exit(1);
});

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
const { Event } = require('../src/models/Event');
const { Attendance } = require('../src/models/Attendance');

// Stub MongoDB collections using in-memory maps backed by real Mongoose validation & bcrypt.
const usersById = new Map();
const usersByEmail = new Map();
const eventsById = new Map();
const attendanceById = new Map();

Event.find = async () => Array.from(eventsById.values());
Event.findById = async (id) => eventsById.get(String(id)) || null;
Event.findByIdAndDelete = async (id) => {
  const doc = eventsById.get(String(id)) || null;
  if (doc) eventsById.delete(String(id));
  return doc;
};
Event.create = async (data) => {
  const items = Array.isArray(data) ? data : [data];
  const created = [];
  for (const item of items) {
    const doc = new Event(item);
    doc.createdAt = new Date();
    doc.save = async () => {
      await doc.validate();
      eventsById.set(doc._id.toString(), doc);
      return doc;
    };
    await doc.validate();
    eventsById.set(doc._id.toString(), doc);
    created.push(doc);
  }
  return Array.isArray(data) ? created : created[0];
};

Attendance.find = async () => Array.from(attendanceById.values());
Attendance.create = async (data) => {
  const doc = new Attendance(data);
  doc.createdAt = new Date();
  await doc.validate();
  attendanceById.set(doc._id.toString(), doc);
  return doc;
};

function makeDoc(data) {
  const doc = new User(data);
  doc.createdAt = doc.createdAt || new Date();
  doc.updatedAt = doc.updatedAt || new Date();
  doc.save = async () => {
    await doc.validate();
    doc.updatedAt = new Date();
    usersById.set(doc._id.toString(), doc);
    usersByEmail.set(doc.email, doc);
    return doc;
  };
  return doc;
}

mongo.isMongoConnected = () => true;

User.find = async () => Array.from(usersById.values());

User.findOne = (query) => {
  const email = query.email ? String(query.email).toLowerCase() : null;
  const found = email ? usersByEmail.get(email) || null : null;
  return {
    select: async (_fields) => found,
    then: (resolve, reject) => Promise.resolve(found).then(resolve, reject),
  };
};

User.findById = async (id) => usersById.get(String(id)) || null;

User.findByIdAndDelete = async (id) => {
  const doc = usersById.get(String(id)) || null;
  if (doc) {
    usersById.delete(String(id));
    usersByEmail.delete(doc.email);
  }
  return doc;
};

User.create = async (data) => {
  const doc = makeDoc(data);
  await doc.validate();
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
    assert.strictEqual(health.body.database, 'connected');

    // 2. Public registration prevents privilege escalation (role forced to 'user')
    const plainPwd = 'StrongPassword123!';
    const reg = await request(server, 'POST', '/api/auth/register', {
      name: 'Alice Johnson',
      email: 'Alice@Example.com',
      password: plainPwd,
      role: 'admin', // attempted escalation — must be ignored!
    });
    assert.strictEqual(reg.status, 201);
    assert.strictEqual(reg.body.user.role, 'user', 'Public signup must always assign user role');
    assert.strictEqual(reg.body.user.passwordHash, undefined);
    const userToken = reg.body.token;
    const aliceId = reg.body.user.id;

    // Verify bcrypt hash
    const stored = usersByEmail.get('alice@example.com');
    assert.strictEqual(await bcrypt.compare(plainPwd, stored.passwordHash), true);
    assert.strictEqual(bcrypt.getRounds(stored.passwordHash), config.bcryptRounds);

    // 3. Standard user CANNOT access ANY admin API (must receive 403 Forbidden)
    const userOverview = await request(server, 'GET', '/api/admin/overview', null, userToken);
    assert.strictEqual(userOverview.status, 403);
    const userList = await request(server, 'GET', '/api/admin/users', null, userToken);
    assert.strictEqual(userList.status, 403);
    const userPromote = await request(
      server,
      'PATCH',
      `/api/admin/users/${aliceId}/role`,
      { role: 'admin' },
      userToken
    );
    assert.strictEqual(userPromote.status, 403);
    const userDelete = await request(
      server,
      'DELETE',
      `/api/admin/users/${aliceId}`,
      null,
      userToken
    );
    assert.strictEqual(userDelete.status, 403);

    // Unauthenticated call to admin API returns 401
    const unauthAdmin = await request(server, 'GET', '/api/admin/overview');
    assert.strictEqual(unauthAdmin.status, 401);

    // 4. Create admin account in DB & login
    const adminHash = await User.hashPassword('AdminSync2026!');
    const adminDoc = await User.create({
      name: 'Admin Eleanor',
      email: 'admin@seniorsync.app',
      passwordHash: adminHash,
      role: 'admin',
    });
    const adminLogin = await request(server, 'POST', '/api/auth/login', {
      email: 'admin@seniorsync.app',
      password: 'AdminSync2026!',
    });
    assert.strictEqual(adminLogin.status, 200);
    assert.strictEqual(adminLogin.body.user.role, 'admin');
    const adminToken = adminLogin.body.token;
    assert.strictEqual(jwt.verify(adminToken, config.jwtSecret).role, 'admin');

    // 5. Admin CAN access MongoDB-backed overview, list users, and manage events & roles
    await Event.create({
      title: 'SeniorSync Health Fair',
      provider: 'Oakridge Center',
      specialty: 'Health Screening',
      location: 'Main Hall',
      dateTime: new Date(Date.now() + 86400000 * 2),
    });
    await Attendance.create({
      userId: aliceId,
      eventTitle: 'Morning Yoga',
      date: '2026-12-30',
      status: 'present',
    });

    const userEventsForbidden = await request(server, 'GET', '/api/admin/events', null, userToken);
    assert.strictEqual(userEventsForbidden.status, 403);

    const adminEventCreated = await request(
      server,
      'POST',
      '/api/admin/events',
      {
        title: 'Winter Wellness Talk',
        description: 'Interactive seminar on joint health and nutrition.',
        provider: 'Dr. Brooks',
        venue: 'Room 204',
        capacity: 45,
        imageUrl: 'https://example.com/wellness.jpg',
        published: true,
        dateTime: new Date(Date.now() + 86400000 * 4).toISOString(),
      },
      adminToken
    );
    assert.strictEqual(adminEventCreated.status, 201);
    const createdEventId = adminEventCreated.body.event.id;
    assert.strictEqual(adminEventCreated.body.event.venue, 'Room 204');
    assert.strictEqual(adminEventCreated.body.event.capacity, 45);
    assert.strictEqual(adminEventCreated.body.event.imageUrl, 'https://example.com/wellness.jpg');

    // Create an unpublished draft event
    const draftEvent = await request(
      server,
      'POST',
      '/api/admin/events',
      {
        title: 'Internal Draft Event',
        description: 'Not ready for users yet.',
        venue: 'Back Office',
        capacity: 10,
        published: false,
        dateTime: new Date(Date.now() + 86400000 * 6).toISOString(),
      },
      adminToken
    );
    assert.strictEqual(draftEvent.status, 201);

    // Registered standard user sees ONLY published events via GET /api/events
    const userVisibleEvents = await request(server, 'GET', '/api/events', null, userToken);
    assert.strictEqual(userVisibleEvents.status, 200);
    assert.ok(userVisibleEvents.body.events.some((e) => e.title === 'Winter Wellness Talk'));
    assert.ok(!userVisibleEvents.body.events.some((e) => e.title === 'Internal Draft Event'));

    const adminEventsList = await request(server, 'GET', '/api/admin/events', null, adminToken);
    assert.strictEqual(adminEventsList.status, 200);
    assert.strictEqual(adminEventsList.body.events.length, 3);

    const adminEventPatch = await request(
      server,
      'PUT',
      `/api/admin/events/${createdEventId}`,
      {
        title: 'Winter Wellness Talk (Updated)',
        venue: 'Grand Hall A',
        capacity: 80,
        completed: true,
      },
      adminToken
    );
    assert.strictEqual(adminEventPatch.status, 200);
    assert.strictEqual(adminEventPatch.body.event.title, 'Winter Wellness Talk (Updated)');
    assert.strictEqual(adminEventPatch.body.event.venue, 'Grand Hall A');
    assert.strictEqual(adminEventPatch.body.event.capacity, 80);
    assert.strictEqual(adminEventPatch.body.event.completed, true);

    const adminOverview = await request(server, 'GET', '/api/admin/overview', null, adminToken);
    assert.strictEqual(adminOverview.status, 200);
    assert.strictEqual(adminOverview.body.stats.totalMembers, 2);
    assert.strictEqual(adminOverview.body.stats.totalUsers, 2);
    assert.strictEqual(adminOverview.body.stats.adminUsers, 1);
    assert.strictEqual(adminOverview.body.stats.totalEvents, 3);
    assert.strictEqual(adminOverview.body.stats.upcomingEventsCount, 2);
    assert.strictEqual(adminOverview.body.stats.attendancePresent, 1);
    assert.strictEqual(adminOverview.body.stats.attendanceRate, 100);
    assert.ok(adminOverview.body.recentRegistrations.length >= 2);
    assert.strictEqual(adminOverview.body.upcomingEvents.length, 2);

    const adminEventDelete = await request(
      server,
      'DELETE',
      `/api/admin/events/${createdEventId}`,
      null,
      adminToken
    );
    assert.strictEqual(adminEventDelete.status, 200);

    const adminUsers = await request(server, 'GET', '/api/admin/users', null, adminToken);
    assert.strictEqual(adminUsers.status, 200);
    assert.strictEqual(adminUsers.body.users.length, 2);
    adminUsers.body.users.forEach((u) => assert.strictEqual(u.passwordHash, undefined));

    // Self-demotion & self-deletion blocked with 400
    const selfDemote = await request(
      server,
      'PATCH',
      `/api/admin/users/${adminDoc._id}/role`,
      { role: 'user' },
      adminToken
    );
    assert.strictEqual(selfDemote.status, 400);
    const selfDelete = await request(
      server,
      'DELETE',
      `/api/admin/users/${adminDoc._id}`,
      null,
      adminToken
    );
    assert.strictEqual(selfDelete.status, 400);

    // Admin can trigger user alert & resolve it via admin endpoint
    const alert = await request(
      server,
      'POST',
      '/api/alerts',
      { message: 'Need assistance with stairs' },
      userToken
    );
    assert.strictEqual(alert.status, 201);
    const adminAlerts = await request(server, 'GET', '/api/admin/alerts', null, adminToken);
    assert.strictEqual(adminAlerts.status, 200);
    assert.ok(adminAlerts.body.alerts.length >= 1);

    const resolved = await request(
      server,
      'PATCH',
      `/api/admin/alerts/${alert.body.alert.id}/resolve`,
      {},
      adminToken
    );
    assert.strictEqual(resolved.status, 200);
    assert.strictEqual(resolved.body.alert.status, 'resolved');

    // Admin can promote & delete another user
    const promote = await request(
      server,
      'PATCH',
      `/api/admin/users/${aliceId}/role`,
      { role: 'admin' },
      adminToken
    );
    assert.strictEqual(promote.status, 200);
    assert.strictEqual(promote.body.user.role, 'admin');

    const del = await request(
      server,
      'DELETE',
      `/api/admin/users/${aliceId}`,
      null,
      adminToken
    );
    assert.strictEqual(del.status, 200);
    assert.strictEqual(del.body.deleted, true);

    // 6. Personalized dashboard, announcements, attendance & notifications
    const dashUser = await request(server, 'POST', '/api/auth/register', {
      name: 'Robert Taylor',
      email: 'robert@seniorsync.app',
      password: 'StrongPassword123!',
    });
    assert.strictEqual(dashUser.status, 201);
    const robertToken = dashUser.body.token;

    // Only admin can publish announcements
    const userAnnForbidden = await request(
      server,
      'POST',
      '/api/announcements',
      { title: 'Blocked', message: 'Not allowed' },
      robertToken
    );
    assert.strictEqual(userAnnForbidden.status, 403);

    const adminAnn = await request(
      server,
      'POST',
      '/api/announcements',
      {
        title: 'Health Fair Tomorrow',
        message: 'Free blood pressure screening at 10 AM.',
        category: 'Health',
        priority: 'important',
        pinned: true,
      },
      adminToken
    );
    assert.strictEqual(adminAnn.status, 201);

    // Mark attendance
    const attPost = await request(
      server,
      'POST',
      '/api/attendance',
      { eventTitle: 'Morning Stretch', status: 'present', note: 'Great class' },
      robertToken
    );
    assert.strictEqual(attPost.status, 201);
    assert.strictEqual(attPost.body.summary.rate, 100);

    // Fetch enriched personalized dashboard
    const dash = await request(server, 'GET', '/api/dashboard', null, robertToken);
    assert.strictEqual(dash.status, 200);
    assert.ok(dash.body.greeting.includes('Robert'));
    assert.ok(Array.isArray(dash.body.announcements));
    assert.ok(dash.body.announcements.some((a) => a.title === 'Health Fair Tomorrow'));
    assert.ok(Array.isArray(dash.body.upcomingEvents));
    assert.ok(Array.isArray(dash.body.eventReminders));
    assert.ok(Array.isArray(dash.body.notifications));
    assert.strictEqual(dash.body.summary.attendancePresentCount, 1);

    // 7. User self-service profile view/edit & MongoDB persistence
    const robertProfileGet = await request(server, 'GET', '/api/profile', null, robertToken);
    assert.strictEqual(robertProfileGet.status, 200);
    assert.strictEqual(robertProfileGet.body.user.email, 'robert@seniorsync.app');

    const robertProfileUpdate = await request(
      server,
      'PUT',
      '/api/profile',
      {
        name: 'Robert M. Taylor',
        phone: '+1-555-8888',
        address: '42 Maple Street, Oakridge',
        bloodType: 'A+',
        bio: 'Retired teacher who loves gardening.',
        emergencyContactName: 'Emma Taylor',
        emergencyContactPhone: '+1-555-7777',
        role: 'admin', // attempted escalation — MUST be ignored
      },
      robertToken
    );
    assert.strictEqual(robertProfileUpdate.status, 200);
    assert.strictEqual(robertProfileUpdate.body.user.name, 'Robert M. Taylor');
    assert.strictEqual(robertProfileUpdate.body.user.phone, '+1-555-8888');
    assert.strictEqual(robertProfileUpdate.body.user.address, '42 Maple Street, Oakridge');
    assert.strictEqual(robertProfileUpdate.body.user.role, 'user', 'User cannot escalate role via profile');

    // Duplicate email rejected on self profile edit
    const dupEmailUpdate = await request(
      server,
      'PUT',
      '/api/profile',
      { email: 'admin@seniorsync.app' },
      robertToken
    );
    assert.strictEqual(dupEmailUpdate.status, 409);

    // Standard user blocked from editing another member via admin API
    const robertId = dashUser.body.user.id;
    const forbiddenAdminEdit = await request(
      server,
      'PUT',
      `/api/admin/users/${robertId}`,
      { name: 'Hacked Name' },
      robertToken
    );
    assert.strictEqual(forbiddenAdminEdit.status, 403);

    // Admin can edit any member's profile in MongoDB
    const adminEditMember = await request(
      server,
      'PUT',
      `/api/admin/users/${robertId}`,
      {
        name: 'Robert Taylor Sr.',
        phone: '+1-555-9999',
        medicalNotes: 'Verified blood pressure cuff at home.',
      },
      adminToken
    );
    assert.strictEqual(adminEditMember.status, 200);
    assert.strictEqual(adminEditMember.body.user.name, 'Robert Taylor Sr.');
    assert.strictEqual(adminEditMember.body.user.phone, '+1-555-9999');
    assert.strictEqual(
      adminEditMember.body.user.medicalNotes,
      'Verified blood pressure cuff at home.'
    );

    console.log('ALL BACKEND RBAC, MONGODB AUTH & ADMIN API TESTS PASSED');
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

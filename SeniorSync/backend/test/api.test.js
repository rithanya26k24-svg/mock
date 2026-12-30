const assert = require('assert');
const http = require('http');
const fs = require('fs');
const path = require('path');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const mongoose = require('mongoose');

const tempDbPath = path.join(__dirname, 'temp-test-db.json');
if (fs.existsSync(tempDbPath)) fs.unlinkSync(tempDbPath);
process.env.DATA_FILE = tempDbPath;

const config = require('../src/config');
const mongo = require('../src/db/mongo');
const { User } = require('../src/models/User');
const { Event } = require('../src/models/Event');
const { Attendance } = require('../src/models/Attendance');
const { Venue } = require('../src/models/Venue');
const { Announcement } = require('../src/models/Announcement');
const { Notification } = require('../src/models/Notification');

// Generic in-memory collection stub backed by REAL Mongoose schema validation & bcrypt.
function stubModel(Model, store, onSave) {
  Model.find = async () => Array.from(store.values());
  Model.findById = async (id) => store.get(String(id)) || null;
  Model.findByIdAndDelete = async (id) => {
    const doc = store.get(String(id)) || null;
    if (doc) store.delete(String(id));
    return doc;
  };
  Model.create = async (data) => {
    const items = Array.isArray(data) ? data : [data];
    const created = [];
    for (const item of items) {
      const doc = new Model(item);
      doc.createdAt = doc.createdAt || new Date();
      doc.updatedAt = doc.updatedAt || new Date();
      doc.save = async () => {
        await doc.validate();
        doc.updatedAt = new Date();
        if (onSave) onSave(doc, store);
        store.set(doc._id.toString(), doc);
        return doc;
      };
      await doc.validate();
      if (onSave) onSave(doc, store);
      store.set(doc._id.toString(), doc);
      created.push(doc);
    }
    return Array.isArray(data) ? created : created[0];
  };
}

const usersById = new Map();
const eventsById = new Map();
const attendanceById = new Map();
const venuesById = new Map();
const announcementsById = new Map();
const notificationsById = new Map();

mongo.isMongoConnected = () => true;

stubModel(User, usersById, (doc, store) => {
  for (const existing of store.values()) {
    if (
      existing.email === doc.email &&
      existing._id.toString() !== doc._id.toString()
    ) {
      const dup = new Error('Duplicate email');
      dup.code = 11000;
      throw dup;
    }
  }
});
User.findOne = (query) => {
  const email = query.email ? String(query.email).toLowerCase() : null;
  const found =
    Array.from(usersById.values()).find((u) => u.email === email) || null;
  return {
    select: async () => found,
    then: (resolve, reject) => Promise.resolve(found).then(resolve, reject),
  };
};

stubModel(Event, eventsById);
stubModel(Attendance, attendanceById);
stubModel(Venue, venuesById);
stubModel(Announcement, announcementsById);
stubModel(Notification, notificationsById);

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
    // 1. Health & Auth + Privilege Escalation Guard
    const health = await request(server, 'GET', '/api/health');
    assert.strictEqual(health.status, 200);
    assert.strictEqual(health.body.database, 'connected');

    const reg = await request(server, 'POST', '/api/auth/register', {
      name: 'Alice Johnson',
      email: 'Alice@Example.com',
      password: 'StrongPassword123!',
      role: 'admin', // attempted escalation
    });
    assert.strictEqual(reg.status, 201);
    assert.strictEqual(reg.body.user.role, 'user');
    assert.strictEqual(reg.body.user.passwordHash, undefined);
    const aliceToken = reg.body.token;
    const aliceId = reg.body.user.id;
    assert.strictEqual(
      await bcrypt.compare(
        'StrongPassword123!',
        usersById.get(aliceId).passwordHash
      ),
      true
    );

    const adminHash = await User.hashPassword('AdminSync2026!');
    await User.create({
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
    const adminToken = adminLogin.body.token;
    assert.strictEqual(jwt.verify(adminToken, config.jwtSecret).role, 'admin');

    // 2. RBAC checks
    assert.strictEqual(
      (await request(server, 'GET', '/api/admin/overview', null, aliceToken)).status,
      403
    );
    assert.strictEqual(
      (await request(server, 'POST', '/api/venues', { name: 'X', address: 'Y' }, aliceToken)).status,
      403
    );

    // 3. Venue Management (Admin CRUD + maps URL generation)
    const venueRes = await request(
      server,
      'POST',
      '/api/venues',
      {
        name: 'Oakridge Community Hall',
        address: '210 Oakridge Ave',
        city: 'Oakridge',
        notes: 'Wheelchair ramp on West side',
        capacity: 120,
      },
      adminToken
    );
    assert.strictEqual(venueRes.status, 201);
    assert.ok(venueRes.body.venue.mapUrl.includes('google.com/maps'));
    const venueId = venueRes.body.venue.id;

    const venueUpdate = await request(
      server,
      'PUT',
      `/api/venues/${venueId}`,
      { notes: 'Free parking behind building' },
      adminToken
    );
    assert.strictEqual(venueUpdate.status, 200);
    assert.strictEqual(venueUpdate.body.venue.notes, 'Free parking behind building');

    // 4. Event Create/Update/Delete + Draft isolation + Auto Notifications
    const evRes = await request(
      server,
      'POST',
      '/api/admin/events',
      {
        title: 'Chair Yoga Morning',
        description: 'Gentle guided stretching.',
        venueId,
        venue: 'Oakridge Community Hall',
        venueAddress: '210 Oakridge Ave',
        capacity: 1, // test capacity enforcement!
        imageUrl: 'https://example.com/yoga.jpg',
        published: true,
        dateTime: new Date(Date.now() + 86400000 * 2).toISOString(),
      },
      adminToken
    );
    assert.strictEqual(evRes.status, 201);
    const evId = evRes.body.event.id;

    // Draft event hidden from user
    await request(
      server,
      'POST',
      '/api/admin/events',
      {
        title: 'Secret Draft',
        venue: 'Back Office',
        capacity: 5,
        published: false,
        dateTime: new Date(Date.now() + 86400000 * 4).toISOString(),
      },
      adminToken
    );

    // Search & filter events
    const searchEv = await request(server, 'GET', '/api/events?q=yoga&filter=available', null, aliceToken);
    assert.strictEqual(searchEv.status, 200);
    assert.strictEqual(searchEv.body.events.length, 1);
    assert.strictEqual(searchEv.body.events[0].availableSpots, 1);

    // User received 'new_event' notification automatically!
    const aliceNotifs = await request(server, 'GET', '/api/notifications?filter=unread', null, aliceToken);
    assert.strictEqual(aliceNotifs.status, 200);
    assert.ok(aliceNotifs.body.unreadCount >= 1);
    const markRead = await request(
      server,
      'PATCH',
      `/api/notifications/${aliceNotifs.body.notifications[0].id}/read`,
      {},
      aliceToken
    );
    assert.strictEqual(markRead.status, 200);
    assert.strictEqual(markRead.body.notification.read, true);

    // 5. Attendance Management: Going / Maybe / Not Going, Duplicate Prevention & Capacity Check
    const rsvp1 = await request(
      server,
      'POST',
      '/api/attendance',
      { eventId: evId, status: 'going', note: 'Excited!' },
      aliceToken
    );
    assert.strictEqual(rsvp1.status, 201);
    assert.strictEqual(rsvp1.body.record.status, 'going');

    // Duplicate RSVP from same user updates instead of duplicating!
    const rsvpUpdate = await request(
      server,
      'POST',
      '/api/attendance',
      { eventId: evId, status: 'maybe', note: 'Checking ride' },
      aliceToken
    );
    assert.strictEqual(rsvpUpdate.status, 200);
    assert.strictEqual(rsvpUpdate.body.updated, true);
    assert.strictEqual(rsvpUpdate.body.record.status, 'maybe');

    const aliceHistory = await request(server, 'GET', '/api/attendance', null, aliceToken);
    assert.strictEqual(aliceHistory.body.records.length, 1, 'No duplicate RSVP records');

    // Admin received attendance notification
    const adminNotifs = await request(server, 'GET', '/api/notifications', null, adminToken);
    assert.ok(adminNotifs.body.notifications.some((n) => n.type === 'attendance'));

    // Event detail reflects live RSVP counts
    const detail = await request(server, 'GET', `/api/events/${evId}`, null, aliceToken);
    assert.strictEqual(detail.status, 200);
    assert.strictEqual(detail.body.event.maybeCount, 1);
    assert.strictEqual(detail.body.event.myResponse, 'maybe');

    // Change back to going, then confirm second user is blocked by capacity=1!
    await request(server, 'POST', '/api/attendance', { eventId: evId, status: 'going' }, aliceToken);
    const bobReg = await request(server, 'POST', '/api/auth/register', {
      name: 'Bob Smith',
      email: 'bob@example.com',
      password: 'StrongPassword123!',
    });
    const bobFull = await request(
      server,
      'POST',
      '/api/attendance',
      { eventId: evId, status: 'going' },
      bobReg.body.token
    );
    assert.strictEqual(bobFull.status, 409, 'Capacity limit must reject overbooking');

    // 6. Admin Attendance Reports (event-wise & member-wise)
    const report = await request(server, 'GET', '/api/admin/attendance/report', null, adminToken);
    assert.strictEqual(report.status, 200);
    assert.ok(report.body.eventReport.length >= 1);
    assert.ok(report.body.memberReport.length >= 2);
    assert.strictEqual(report.body.records.length, 1);

    // 7. Announcements MongoDB CRUD + Search + Auto Notification
    const annRes = await request(
      server,
      'POST',
      '/api/announcements',
      {
        title: 'Flu Shot Clinic',
        message: 'Free vaccines this Friday.',
        category: 'Health',
        priority: 'important',
        pinned: true,
      },
      adminToken
    );
    assert.strictEqual(annRes.status, 201);
    const annId = annRes.body.announcement.id;
    const annSearch = await request(server, 'GET', '/api/announcements?q=flu&priority=important', null, aliceToken);
    assert.strictEqual(annSearch.status, 200);
    assert.strictEqual(annSearch.body.announcements.length, 1);
    const annEdit = await request(
      server,
      'PUT',
      `/api/announcements/${annId}`,
      { title: 'Flu Shot Clinic (Extended)' },
      adminToken
    );
    assert.strictEqual(annEdit.status, 200);
    assert.strictEqual(annEdit.body.announcement.title, 'Flu Shot Clinic (Extended)');
    const annDel = await request(server, 'DELETE', `/api/announcements/${annId}`, null, adminToken);
    assert.strictEqual(annDel.status, 200);

    // 8. Member Management: Search, Filter, Deactivate & Login Blocking
    const searchMembers = await request(server, 'GET', '/api/admin/users?q=bob&status=active', null, adminToken);
    assert.strictEqual(searchMembers.status, 200);
    assert.strictEqual(searchMembers.body.users.length, 1);

    const deactivate = await request(
      server,
      'PATCH',
      `/api/admin/users/${bobReg.body.user.id}/status`,
      { active: false },
      adminToken
    );
    assert.strictEqual(deactivate.status, 200);
    assert.strictEqual(deactivate.body.user.active, false);

    const bobLoginBlocked = await request(server, 'POST', '/api/auth/login', {
      email: 'bob@example.com',
      password: 'StrongPassword123!',
    });
    assert.strictEqual(bobLoginBlocked.status, 403, 'Deactivated user cannot log in');

    // Profile self-update works & blocks privilege escalation
    const profEdit = await request(
      server,
      'PUT',
      '/api/profile',
      { name: 'Alice M. Johnson', phone: '+1-555-1234', role: 'admin' },
      aliceToken
    );
    assert.strictEqual(profEdit.status, 200);
    assert.strictEqual(profEdit.body.user.role, 'user');

    // Clean up venue & event
    assert.strictEqual((await request(server, 'DELETE', `/api/venues/${venueId}`, null, adminToken)).status, 200);
    assert.strictEqual((await request(server, 'DELETE', `/api/admin/events/${evId}`, null, adminToken)).status, 200);

    console.log('ALL FULL-STACK SENIORSYNC API, RSVP, VENUE, ANNOUNCEMENT, NOTIFICATION & RBAC TESTS PASSED');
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

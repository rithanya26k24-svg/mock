const express = require('express');
const { User, EMAIL_REGEX, ROLES } = require('../models/User');
const { Event } = require('../models/Event');
const { Attendance, normalizeStatus } = require('../models/Attendance');
const { Venue } = require('../models/Venue');
const { notifyAllActiveUsers } = require('../services/notify');
const { loadDb, saveDb } = require('../db/store');
const { isMongoConnected } = require('../db/mongo');
const { authRequired, requireAdmin } = require('../middleware/auth');

const router = express.Router();

// Protect every admin route with JWT authentication + admin role authorization.
router.use(authRequired, requireAdmin);

function toSafe(doc) {
  return doc && typeof doc.toSafeObject === 'function' ? doc.toSafeObject() : doc;
}

/**
 * GET /api/admin/overview
 * System-wide administration summary & statistics queried directly from MongoDB.
 */
router.get('/overview', async (_req, res) => {
  try {
    const [usersRaw, eventsRaw, attendanceRaw] = await Promise.all([
      User.find({}),
      Event.find({}),
      Attendance.find({}),
    ]);

    const safeUsers = usersRaw.map(toSafe);
    const safeEvents = eventsRaw.map(toSafe);
    const safeAttendance = attendanceRaw.map(toSafe);

    const recentRegistrations = [...safeUsers]
      .sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0))
      .slice(0, 5);

    const upcomingEvents = safeEvents
      .filter((e) => !e.completed)
      .sort((a, b) => new Date(a.dateTime || 0) - new Date(b.dateTime || 0))
      .slice(0, 5);

    const attendanceTotal = safeAttendance.length;
    const attendancePresent = safeAttendance.filter(
      (r) => normalizeStatus(r.status) === 'going'
    ).length;
    const attendanceRate =
      attendanceTotal === 0
        ? 0
        : Math.round((attendancePresent / attendanceTotal) * 100);

    const db = loadDb();
    const activeAlerts = db.alerts.filter((a) => a.status === 'active');
    const resolvedAlerts = db.alerts.filter((a) => a.status === 'resolved');

    return res.json({
      stats: {
        totalMembers: safeUsers.length,
        totalUsers: safeUsers.length,
        standardUsers: safeUsers.filter((u) => u.role === 'user').length,
        adminUsers: safeUsers.filter((u) => u.role === 'admin').length,
        totalEvents: safeEvents.length,
        upcomingEventsCount: safeEvents.filter((e) => !e.completed).length,
        attendanceTotal,
        attendancePresent,
        attendanceRate,
        activeAlerts: activeAlerts.length,
        resolvedAlerts: resolvedAlerts.length,
        totalMedications: db.medications.length,
        totalVitals: db.vitals.length,
      },
      database: isMongoConnected() ? 'connected' : 'disconnected',
      recentRegistrations,
      upcomingEvents,
      recentAlerts: [...db.alerts]
        .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt))
        .slice(0, 5),
    });
  } catch (err) {
    console.error('Admin overview error:', err);
    return res.status(500).json({ error: 'Could not load admin overview.' });
  }
});

/**
 * GET /api/admin/users
 * Lists all registered member accounts from MongoDB (never includes password hashes).
 */
router.get('/users', async (req, res) => {
  try {
    const q = String(req.query.q || '').trim().toLowerCase();
    const status = String(req.query.status || 'all').toLowerCase();
    const roleFilter = String(req.query.role || 'all').toLowerCase();

    const users = await User.find({});
    let safeUsers = users.map(toSafe);

    if (status === 'active') {
      safeUsers = safeUsers.filter((u) => u.active !== false);
    } else if (status === 'inactive') {
      safeUsers = safeUsers.filter((u) => u.active === false);
    }
    if (roleFilter === 'user' || roleFilter === 'admin') {
      safeUsers = safeUsers.filter((u) => u.role === roleFilter);
    }
    if (q) {
      safeUsers = safeUsers.filter(
        (u) =>
          (u.name || '').toLowerCase().includes(q) ||
          (u.email || '').toLowerCase().includes(q) ||
          (u.phone || '').toLowerCase().includes(q)
      );
    }
    safeUsers.sort((a, b) => (a.name || '').localeCompare(b.name || ''));
    return res.json({ users: safeUsers });
  } catch (err) {
    console.error('Admin list users error:', err);
    return res.status(500).json({ error: 'Could not load users.' });
  }
});

/**
 * PATCH /api/admin/users/:id/status
 * Activate or deactivate a member account in MongoDB.
 */
router.patch('/users/:id/status', async (req, res) => {
  try {
    const { active } = req.body || {};
    if (typeof active !== 'boolean') {
      return res
        .status(400)
        .json({ error: 'active must be a boolean (true or false).' });
    }
    if (req.params.id === req.user.id && active === false) {
      return res
        .status(400)
        .json({ error: 'Administrators cannot deactivate their own account.' });
    }
    const target = await User.findById(req.params.id);
    if (!target) {
      return res.status(404).json({ error: 'Member not found.' });
    }
    target.active = active;
    await target.save();
    return res.json({ user: target.toSafeObject() });
  } catch (err) {
    console.error('Admin toggle status error:', err);
    return res.status(500).json({ error: 'Could not update member status.' });
  }
});

router.get('/users/:id', async (req, res) => {
  try {
    const target = await User.findById(req.params.id);
    if (!target) {
      return res.status(404).json({ error: 'Member not found.' });
    }
    return res.json({ user: toSafe(target) });
  } catch (err) {
    console.error('Admin get user error:', err);
    return res.status(500).json({ error: 'Could not load member.' });
  }
});

async function adminUpdateMember(req, res) {
  try {
    const target = await User.findById(req.params.id);
    if (!target) {
      return res.status(404).json({ error: 'Member not found.' });
    }
    const body = req.body || {};

    if (body.name !== undefined) {
      const cleanName = String(body.name).trim();
      if (cleanName.length < 2) {
        return res
          .status(400)
          .json({ error: 'Name must be at least 2 characters.' });
      }
      target.name = cleanName;
    }

    if (body.email !== undefined) {
      const cleanEmail = String(body.email).trim().toLowerCase();
      if (!EMAIL_REGEX.test(cleanEmail)) {
        return res
          .status(400)
          .json({ error: 'Please provide a valid email address.' });
      }
      if (cleanEmail !== target.email) {
        const existing = await User.findOne({ email: cleanEmail });
        if (existing && existing._id.toString() !== target._id.toString()) {
          return res
            .status(409)
            .json({ error: 'That email address is already in use.' });
        }
        target.email = cleanEmail;
      }
    }

    if (body.age !== undefined) {
      if (body.age === null || body.age === '') {
        target.age = null;
      } else {
        const parsedAge = Number(body.age);
        if (Number.isNaN(parsedAge) || parsedAge < 1 || parsedAge > 130) {
          return res
            .status(400)
            .json({ error: 'Age must be between 1 and 130.' });
        }
        target.age = parsedAge;
      }
    }

    const stringFields = [
      'phone',
      'bloodType',
      'address',
      'bio',
      'emergencyContactName',
      'emergencyContactPhone',
      'medicalNotes',
    ];
    for (const field of stringFields) {
      if (body[field] !== undefined) {
        target[field] = String(body[field] ?? '').trim();
      }
    }

    if (body.role !== undefined) {
      if (!ROLES.includes(body.role)) {
        return res
          .status(400)
          .json({ error: 'Role must be "user" or "admin".' });
      }
      if (req.params.id === req.user.id && body.role !== 'admin') {
        return res
          .status(400)
          .json({ error: 'Administrators cannot remove their own admin role.' });
      }
      target.role = body.role;
    }

    await target.save();
    return res.json({ user: target.toSafeObject() });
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
        .json({ error: firstErr ? firstErr.message : 'Invalid member data.' });
    }
    console.error('Admin update member error:', err);
    return res.status(500).json({ error: 'Could not update member profile.' });
  }
}

router.put('/users/:id', adminUpdateMember);
router.patch('/users/:id', adminUpdateMember);

/**
 * PATCH /api/admin/users/:id/role
 * Updates a member's role ('user' <-> 'admin'). Prevents admin self-demotion.
 */
router.patch('/users/:id/role', async (req, res) => {
  try {
    const { role } = req.body || {};
    if (!ROLES.includes(role)) {
      return res.status(400).json({ error: 'Role must be "user" or "admin".' });
    }
    if (req.params.id === req.user.id && role !== 'admin') {
      return res
        .status(400)
        .json({ error: 'Administrators cannot remove their own admin role.' });
    }

    const target = await User.findById(req.params.id);
    if (!target) {
      return res.status(404).json({ error: 'User not found.' });
    }
    target.role = role;
    await target.save();

    return res.json({ user: target.toSafeObject() });
  } catch (err) {
    console.error('Admin update role error:', err);
    return res.status(500).json({ error: 'Could not update user role.' });
  }
});

/**
 * DELETE /api/admin/users/:id
 * Deletes a member account. Prevents admin self-deletion.
 */
router.delete('/users/:id', async (req, res) => {
  try {
    if (req.params.id === req.user.id) {
      return res
        .status(400)
        .json({ error: 'Administrators cannot delete their own account.' });
    }

    const deleted = await User.findByIdAndDelete(req.params.id);
    if (!deleted) {
      return res.status(404).json({ error: 'User not found.' });
    }
    return res.json({ deleted: true, id: req.params.id });
  } catch (err) {
    console.error('Admin delete user error:', err);
    return res.status(500).json({ error: 'Could not delete user.' });
  }
});

/**
 * Admin Event Management (MongoDB-backed)
 */
router.get('/events', async (_req, res) => {
  try {
    const events = await Event.find({});
    const safeEvents = events
      .map(toSafe)
      .sort((a, b) => new Date(a.dateTime || 0) - new Date(b.dateTime || 0));
    return res.json({ events: safeEvents });
  } catch (err) {
    console.error('Admin list events error:', err);
    return res.status(500).json({ error: 'Could not load events.' });
  }
});

router.post('/events', async (req, res) => {
  try {
    const {
      title,
      description,
      notes,
      provider,
      specialty,
      venue,
      location,
      capacity,
      imageUrl,
      published,
      dateTime,
    } = req.body || {};
    if (!title || !dateTime) {
      return res
        .status(400)
        .json({ error: 'Event title and dateTime are required.' });
    }
    const parsedCapacity =
      capacity !== undefined && capacity !== null && capacity !== ''
        ? Number(capacity)
        : 50;
    if (Number.isNaN(parsedCapacity) || parsedCapacity < 1) {
      return res
        .status(400)
        .json({ error: 'Capacity must be a positive number.' });
    }

    const created = await Event.create({
      title: String(title).trim(),
      description: String(description ?? notes ?? '').trim(),
      provider: provider ? String(provider).trim() : 'SeniorSync Center',
      specialty: specialty ? String(specialty).trim() : 'Community Event',
      venue: String(venue ?? location ?? '').trim(),
      venueAddress: req.body.venueAddress ? String(req.body.venueAddress).trim() : '',
      venueNotes: req.body.venueNotes ? String(req.body.venueNotes).trim() : '',
      venueMapUrl: req.body.venueMapUrl ? String(req.body.venueMapUrl).trim() : '',
      venueId: req.body.venueId ? String(req.body.venueId) : null,
      capacity: parsedCapacity,
      imageUrl: imageUrl ? String(imageUrl).trim() : '',
      published: published !== false,
      dateTime: new Date(dateTime),
      createdBy: req.user.id,
    });
    const safe = toSafe(created);
    if (safe.published) {
      await notifyAllActiveUsers({
        type: 'new_event',
        title: `New Event: ${safe.title}`,
        message: safe.venue
          ? `Scheduled at ${safe.venue}. Tap to RSVP!`
          : 'A new event is available. Tap to RSVP!',
        eventId: safe.id,
        scheduledFor: created.dateTime,
      });
    }
    return res.status(201).json({ event: safe });
  } catch (err) {
    if (err && err.name === 'ValidationError') {
      return res.status(400).json({ error: err.message });
    }
    console.error('Admin create event error:', err);
    return res.status(500).json({ error: 'Could not create event.' });
  }
});

async function adminUpdateEvent(req, res) {
  try {
    const ev = await Event.findById(req.params.id);
    if (!ev) {
      return res.status(404).json({ error: 'Event not found.' });
    }
    const {
      title,
      description,
      notes,
      provider,
      specialty,
      venue,
      location,
      capacity,
      imageUrl,
      published,
      dateTime,
      completed,
    } = req.body || {};
    if (title !== undefined) ev.title = String(title).trim();
    if (description !== undefined || notes !== undefined) {
      ev.description = String(description ?? notes ?? '').trim();
    }
    if (provider !== undefined) ev.provider = String(provider).trim();
    if (specialty !== undefined) ev.specialty = String(specialty).trim();
    if (venue !== undefined || location !== undefined) {
      ev.venue = String(venue ?? location ?? '').trim();
    }
    if (req.body.venueAddress !== undefined) {
      ev.venueAddress = String(req.body.venueAddress ?? '').trim();
    }
    if (req.body.venueNotes !== undefined) {
      ev.venueNotes = String(req.body.venueNotes ?? '').trim();
    }
    if (req.body.venueMapUrl !== undefined) {
      ev.venueMapUrl = String(req.body.venueMapUrl ?? '').trim();
    }
    if (req.body.venueId !== undefined) {
      ev.venueId = req.body.venueId ? String(req.body.venueId) : null;
    }
    if (capacity !== undefined && capacity !== null && capacity !== '') {
      const parsedCap = Number(capacity);
      if (Number.isNaN(parsedCap) || parsedCap < 1) {
        return res
          .status(400)
          .json({ error: 'Capacity must be a positive number.' });
      }
      ev.capacity = parsedCap;
    }
    if (imageUrl !== undefined) ev.imageUrl = String(imageUrl ?? '').trim();
    if (published !== undefined) ev.published = Boolean(published);
    if (dateTime !== undefined) ev.dateTime = new Date(dateTime);
    if (completed !== undefined) ev.completed = Boolean(completed);
    await ev.save();
    const safe = toSafe(ev);
    if (safe.published) {
      await notifyAllActiveUsers({
        type: 'event_update',
        title: `Event Updated: ${safe.title}`,
        message: safe.venue
          ? `Details updated • Venue: ${safe.venue}.`
          : 'Check the latest event details.',
        eventId: safe.id,
        scheduledFor: ev.dateTime,
      });
    }
    return res.json({ event: safe });
  } catch (err) {
    if (err && err.name === 'ValidationError') {
      return res.status(400).json({ error: err.message });
    }
    console.error('Admin update event error:', err);
    return res.status(500).json({ error: 'Could not update event.' });
  }
}

router.put('/events/:id', adminUpdateEvent);
router.patch('/events/:id', adminUpdateEvent);

router.delete('/events/:id', async (req, res) => {
  try {
    const deleted = await Event.findByIdAndDelete(req.params.id);
    if (!deleted) {
      return res.status(404).json({ error: 'Event not found.' });
    }
    return res.json({ deleted: true, id: req.params.id });
  } catch (err) {
    console.error('Admin delete event error:', err);
    return res.status(500).json({ error: 'Could not delete event.' });
  }
});

/**
 * GET /api/admin/attendance/report
 * Returns complete attendance records plus event-wise and member-wise reports from MongoDB.
 */
router.get('/attendance/report', async (_req, res) => {
  try {
    const [attendanceRaw, usersRaw, eventsRaw] = await Promise.all([
      Attendance.find({}),
      User.find({}),
      Event.find({}),
    ]);

    const records = attendanceRaw
      .map(toSafe)
      .sort((a, b) => new Date(b.recordedAt || 0) - new Date(a.recordedAt || 0));
    const users = usersRaw.map(toSafe);
    const events = eventsRaw.map(toSafe);

    const userNameMap = new Map(users.map((u) => [u.id, u.name]));

    const eventReport = events.map((ev) => {
      const evRows = records.filter((r) => r.eventId === ev.id);
      const going = evRows.filter((r) => normalizeStatus(r.status) === 'going').length;
      const maybe = evRows.filter((r) => normalizeStatus(r.status) === 'maybe').length;
      const notGoing = evRows.filter(
        (r) => normalizeStatus(r.status) === 'not_going'
      ).length;
      return {
        eventId: ev.id,
        eventTitle: ev.title,
        venue: ev.venue,
        dateTime: ev.dateTime,
        capacity: ev.capacity ?? 50,
        going,
        maybe,
        notGoing,
        totalResponses: evRows.length,
        availableSpots: Math.max(0, (ev.capacity ?? 50) - going),
      };
    });

    const memberReport = users
      .filter((u) => u.role === 'user')
      .map((u) => {
        const uRows = records.filter((r) => r.userId === u.id);
        const going = uRows.filter((r) => normalizeStatus(r.status) === 'going').length;
        const maybe = uRows.filter((r) => normalizeStatus(r.status) === 'maybe').length;
        const notGoing = uRows.filter(
          (r) => normalizeStatus(r.status) === 'not_going'
        ).length;
        return {
          userId: u.id,
          name: u.name,
          email: u.email,
          active: u.active !== false,
          going,
          maybe,
          notGoing,
          totalResponses: uRows.length,
          attendanceRate:
            uRows.length === 0 ? 0 : Math.round((going / uRows.length) * 100),
        };
      });

    const total = records.length;
    const totalGoing = records.filter(
      (r) => normalizeStatus(r.status) === 'going'
    ).length;

    return res.json({
      summary: {
        totalRecords: total,
        going: totalGoing,
        maybe: records.filter((r) => normalizeStatus(r.status) === 'maybe').length,
        notGoing: records.filter(
          (r) => normalizeStatus(r.status) === 'not_going'
        ).length,
        attendanceRate: total === 0 ? 0 : Math.round((totalGoing / total) * 100),
      },
      records: records.map((r) => ({
        ...r,
        userName: r.userName || userNameMap.get(r.userId) || 'Member',
      })),
      eventReport,
      memberReport,
      venuesCount: (await Venue.find({})).length,
    });
  } catch (err) {
    console.error('Admin attendance report error:', err);
    return res.status(500).json({ error: 'Could not load attendance report.' });
  }
});

/**
 * GET /api/admin/alerts
 * Returns all system-wide alerts across members.
 */
router.get('/alerts', (_req, res) => {
  const db = loadDb();
  const alerts = [...db.alerts].sort(
    (a, b) => new Date(b.createdAt) - new Date(a.createdAt)
  );
  return res.json({ alerts });
});

/**
 * PATCH /api/admin/alerts/:id/resolve
 * Resolves any alert system-wide.
 */
router.patch('/alerts/:id/resolve', (req, res) => {
  const db = loadDb();
  const alert = db.alerts.find((a) => a.id === req.params.id);
  if (!alert) {
    return res.status(404).json({ error: 'Alert not found.' });
  }
  alert.status = 'resolved';
  alert.resolvedAt = new Date().toISOString();
  alert.resolvedBy = req.user.email;
  saveDb(db);
  return res.json({ alert });
});

module.exports = router;

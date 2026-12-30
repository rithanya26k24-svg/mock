/**
 * Local file-backed database fallback for SeniorSync.
 *
 * Used automatically when MongoDB Atlas is not configured or temporarily
 * unreachable. Implements the small subset of the Mongoose model API used by
 * the API routes while still validating documents against the real Mongoose
 * schemas and hashing passwords with bcryptjs.
 */
const fs = require('fs');
const path = require('path');
const bcrypt = require('bcryptjs');
const config = require('../config');
const { User } = require('../models/User');
const { Event } = require('../models/Event');
const { Attendance } = require('../models/Attendance');
const { Venue } = require('../models/Venue');
const { Announcement } = require('../models/Announcement');
const { Notification } = require('../models/Notification');

const LOCAL_FILE = path.join(
  path.dirname(config.dataFile),
  process.env.LOCAL_DB_FILE || 'seniorsync-local-db.json'
);

const COLLECTIONS = {
  users: User,
  events: Event,
  attendance: Attendance,
  venues: Venue,
  announcements: Announcement,
  notifications: Notification,
};

let cache = null;
let patched = false;

function emptyDb() {
  return {
    users: [],
    events: [],
    attendance: [],
    venues: [],
    announcements: [],
    notifications: [],
  };
}

function load() {
  if (cache) return cache;
  const dir = path.dirname(LOCAL_FILE);
  if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
  if (!fs.existsSync(LOCAL_FILE)) {
    cache = emptyDb();
    persist();
    return cache;
  }
  try {
    const parsed = JSON.parse(fs.readFileSync(LOCAL_FILE, 'utf8'));
    cache = { ...emptyDb(), ...parsed };
  } catch (err) {
    console.warn('[LocalDB] Failed to read local database, starting fresh:', err.message);
    cache = emptyDb();
    persist();
  }
  return cache;
}

function persist() {
  const dir = path.dirname(LOCAL_FILE);
  if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
  const tmp = `${LOCAL_FILE}.tmp`;
  fs.writeFileSync(tmp, JSON.stringify(cache, null, 2), 'utf8');
  fs.renameSync(tmp, LOCAL_FILE);
}

function idOf(raw) {
  return String(raw._id || raw.id || '');
}

function matches(raw, query) {
  if (!query || typeof query !== 'object') return true;
  return Object.entries(query).every(([key, expected]) => {
    const actual = raw[key];
    if (expected && typeof expected === 'object' && Array.isArray(expected.$in)) {
      return expected.$in.some((v) => String(v) === String(actual));
    }
    return String(actual) === String(expected);
  });
}

function attachSave(doc, collection) {
  doc.save = async function save() {
    await doc.validate();
    doc.updatedAt = new Date();
    const raw = doc.toObject();
    const idx = collection.findIndex((row) => idOf(row) === idOf(raw));
    if (idx >= 0) {
      collection[idx] = raw;
    } else {
      collection.push(raw);
    }
    persist();
    return doc;
  };
  return doc;
}

function hydrate(Model, raw) {
  const doc = new Model(raw);
  doc.isNew = false;
  const collection = load()[collectionNameFor(Model)];
  return attachSave(doc, collection);
}

function collectionNameFor(Model) {
  return Object.keys(COLLECTIONS).find((key) => COLLECTIONS[key] === Model);
}

function duplicateError(message) {
  const err = new Error(message);
  err.code = 11000;
  return err;
}

function patchModel(Model, collectionName) {
  const collection = () => load()[collectionName];

  Model.create = async function create(data) {
    const items = Array.isArray(data) ? data : [data];
    const created = [];
    for (const item of items) {
      const doc = new Model(item);
      await doc.validate();
      const now = new Date();
      if (!doc.createdAt) doc.createdAt = now;
      if (!doc.updatedAt) doc.updatedAt = now;
      const raw = doc.toObject();

      if (collectionName === 'users') {
        const dup = collection().find(
          (u) => String(u.email).toLowerCase() === String(raw.email).toLowerCase()
        );
        if (dup) throw duplicateError('Duplicate email');
      }
      if (collectionName === 'attendance' && raw.eventId) {
        const dup = collection().find(
          (a) => a.userId === raw.userId && a.eventId === raw.eventId
        );
        if (dup) throw duplicateError('Duplicate attendance registration');
      }

      collection().push(raw);
      persist();
      doc.isNew = false;
      created.push(attachSave(doc, collection()));
    }
    return Array.isArray(data) ? created : created[0];
  };

  Model.find = async function find(query = {}) {
    return collection()
      .filter((raw) => matches(raw, query))
      .map((raw) => hydrate(Model, raw));
  };

  Model.findOne = function findOne(query = {}) {
    const raw = collection().find((row) => matches(row, query)) || null;
    const doc = raw ? hydrate(Model, raw) : null;
    return {
      select: async () => doc,
      then: (resolve, reject) => Promise.resolve(doc).then(resolve, reject),
    };
  };

  Model.findById = async function findById(id) {
    const target = id === undefined || id === null ? null : String(id);
    const raw = collection().find((row) => idOf(row) === target) || null;
    return raw ? hydrate(Model, raw) : null;
  };

  Model.findByIdAndDelete = async function findByIdAndDelete(id) {
    const target = id === undefined || id === null ? null : String(id);
    const rows = collection();
    const idx = rows.findIndex((row) => idOf(row) === target);
    if (idx < 0) return null;
    const [removed] = rows.splice(idx, 1);
    persist();
    return hydrate(Model, removed);
  };
}

function activate() {
  load();
  if (patched) return;
  patched = true;
  for (const [name, Model] of Object.entries(COLLECTIONS)) {
    patchModel(Model, name);
  }
  console.log(`[LocalDB] File-backed storage active at ${LOCAL_FILE}`);
}

function daysAhead(days, hour = 10, minute = 0) {
  const d = new Date();
  d.setDate(d.getDate() + days);
  d.setHours(hour, minute, 0, 0);
  return d;
}

function dateKeyDaysAgo(days) {
  const d = new Date();
  d.setDate(d.getDate() - days);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

async function seedLocalData() {
  activate();
  const db = load();
  const userHash = bcrypt.hashSync('SeniorSync2026!', 10);
  const adminHash = bcrypt.hashSync('AdminSync2026!', 10);

  if (db.users.length === 0) {
    const senior = await User.create({
      name: 'Margaret Chen',
      email: 'user@seniorsync.app',
      passwordHash: userHash,
      role: 'user',
      age: 74,
      phone: '+1-555-0101',
      bloodType: 'O+',
      medicalNotes:
        'Mild hypertension, Type 2 diabetes managed with diet & oral medication. Penicillin allergy.',
    });
    await User.create({
      name: 'Margaret Chen',
      email: 'margaret@seniorsync.app',
      passwordHash: userHash,
      role: 'user',
      age: 74,
      phone: '+1-555-0101',
    });
    await User.create({
      name: 'Admin Eleanor',
      email: 'admin@seniorsync.app',
      passwordHash: adminHash,
      role: 'admin',
      phone: '+1-555-0199',
    });

    if (db.events.length === 0) {
      await Event.create([
        {
          title: 'Annual Cardiac Checkup Camp',
          description:
            'Complimentary blood pressure, pulse, and ECG screenings conducted by licensed cardiologists.',
          provider: 'Dr. Elena Patel',
          specialty: 'Health Screening',
          venue: 'Bayview Health Center, Suite 402',
          capacity: 60,
          published: true,
          dateTime: daysAhead(1, 10, 30),
          createdBy: senior.id,
        },
        {
          title: 'Community Morning Yoga',
          description:
            'Gentle chair yoga and balance stretching designed specifically for older adults.',
          provider: 'Oakridge Senior Center',
          specialty: 'Wellness Event',
          venue: 'Main Hall, Room B',
          capacity: 30,
          published: true,
          dateTime: daysAhead(3, 9, 0),
          createdBy: senior.id,
        },
        {
          title: 'Seasonal Flu Vaccination Clinic',
          description:
            'Walk-in flu shots available for all registered SeniorSync members. Please bring your member ID.',
          provider: 'SeniorSync Care Team',
          specialty: 'Immunization',
          venue: 'Oakridge Community Hall',
          capacity: 120,
          published: true,
          dateTime: daysAhead(5, 9, 30),
          createdBy: senior.id,
        },
      ]);
    }
    if (db.venues.length === 0) {
      await Venue.create([
        {
          name: 'Oakridge Community Hall',
          address: '210 Oakridge Avenue',
          city: 'Oakridge',
          notes: 'Wheelchair accessible entrance on West side. Free parking.',
          capacity: 120,
          createdBy: senior.id,
        },
        {
          name: 'Bayview Health Center',
          address: '450 Bayview Blvd, Suite 402',
          city: 'Bayview',
          notes: 'Elevator access directly to Suite 402.',
          capacity: 60,
          createdBy: senior.id,
        },
      ]);
    }
    if (db.announcements.length === 0) {
      await Announcement.create([
        {
          title: 'Seasonal Flu Vaccination Clinic',
          message:
            'Complimentary flu shots are available this Friday from 9:00 AM to 2:00 PM at Oakridge Community Hall.',
          category: 'Health',
          priority: 'important',
          pinned: true,
          published: true,
          author: 'Admin Eleanor',
        },
        {
          title: 'Morning Walking Club Schedule Update',
          message:
            'Starting Monday, the walking group meets at 8:00 AM near the Garden Pavilion.',
          category: 'Community',
          priority: 'info',
          pinned: false,
          published: true,
          author: 'Admin Eleanor',
        },
      ]);
    }
    if (db.attendance.length === 0) {
      await Attendance.create([
        {
          userId: senior.id,
          userName: senior.name,
          eventTitle: 'Morning Wellness Check-In',
          date: dateKeyDaysAgo(1),
          status: 'going',
          note: 'Attended on time.',
        },
        {
          userId: senior.id,
          userName: senior.name,
          eventTitle: 'Nutrition Workshop',
          date: dateKeyDaysAgo(2),
          status: 'going',
          note: 'Great participation.',
        },
        {
          userId: senior.id,
          userName: senior.name,
          eventTitle: 'Walking Club',
          date: dateKeyDaysAgo(3),
          status: 'maybe',
          note: 'Doctor appointment conflict.',
        },
      ]);
    }
    if (db.notifications.length === 0) {
      await Notification.create({
        userId: senior.id,
        audience: 'user',
        type: 'event_reminder',
        title: 'Welcome to SeniorSync',
        message: 'Check upcoming community events and RSVP to reserve your spot.',
        read: false,
      });
    }
  }
}

module.exports = {
  LOCAL_FILE,
  activate,
  seedLocalData,
};

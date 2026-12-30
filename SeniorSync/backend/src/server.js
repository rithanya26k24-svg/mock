const os = require('os');
const express = require('express');
const cors = require('cors');
const config = require('./config');
const { loadDb } = require('./db/store');
const { connectMongo, isMongoConnected, getDbMode } = require('./db/mongo');
const { seedDemoUsers } = require('./db/seedUsers');
const { seedLocalData } = require('./db/localDb');

const authRoutes = require('./routes/auth');
const adminRoutes = require('./routes/admin');
const eventsRoutes = require('./routes/events');
const venueRoutes = require('./routes/venues');
const profileRoutes = require('./routes/profile');
const dashboardRoutes = require('./routes/dashboard');
const medicationRoutes = require('./routes/medications');
const vitalRoutes = require('./routes/vitals');
const appointmentRoutes = require('./routes/appointments');
const contactRoutes = require('./routes/contacts');
const checkinRoutes = require('./routes/checkins');
const alertRoutes = require('./routes/alerts');
const announcementRoutes = require('./routes/announcements');
const attendanceRoutes = require('./routes/attendance');
const notificationRoutes = require('./routes/notifications');

function getLanAddresses() {
  const results = [];
  const interfaces = os.networkInterfaces();
  for (const name of Object.keys(interfaces)) {
    for (const iface of interfaces[name] || []) {
      if (iface.family === 'IPv4' && !iface.internal) {
        results.push({ name, address: iface.address });
      }
    }
  }
  return results;
}

function createApp() {
  loadDb(); // Ensure local domain seed store is initialized.

  const app = express();
  app.use(
    cors({
      origin: '*',
      methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
      allowedHeaders: ['Content-Type', 'Authorization', 'Accept'],
    })
  );
  app.use(express.json({ limit: '1mb' }));

  // Lightweight request logger to aid connectivity diagnostics.
  app.use((req, res, next) => {
    const start = Date.now();
    res.on('finish', () => {
      const ms = Date.now() - start;
      console.log(`[API] ${req.method} ${req.originalUrl} -> ${res.statusCode} (${ms}ms)`);
    });
    next();
  });

  // Tolerate Server URLs accidentally set to "<host>:3000/api/health" (the
  // browser verification URL). Rewrite /api/health/<route> -> /api/<route>
  // so already-installed APKs work without needing an update.
  app.use((req, _res, next) => {
    if (req.url.startsWith('/api/health/')) {
      req.url = `/api${req.url.slice('/api/health'.length)}`;
      console.warn(`[API] Normalized path ${req.originalUrl} -> ${req.url}`);
    } else if (req.url.startsWith('/health/')) {
      req.url = `/api${req.url.slice('/health'.length)}`;
      console.warn(`[API] Normalized path ${req.originalUrl} -> ${req.url}`);
    }
    next();
  });

  app.get('/api/health', (_req, res) => {
    const mode = getDbMode();
    res.json({
      status: 'ok',
      service: 'SeniorSync API',
      database: isMongoConnected() ? 'connected' : 'disconnected',
      storage: mode,
      mode:
        mode === 'mongodb'
          ? 'MongoDB Atlas'
          : mode === 'local'
            ? 'Local file-backed storage'
            : 'Database unavailable',
      timestamp: new Date().toISOString(),
    });
  });

  app.use('/api/auth', authRoutes);
  app.use('/api/admin', adminRoutes);
  app.use('/api/events', eventsRoutes);
  app.use('/api/venues', venueRoutes);
  app.use('/api/profile', profileRoutes);
  app.use('/api/dashboard', dashboardRoutes);
  app.use('/api/medications', medicationRoutes);
  app.use('/api/vitals', vitalRoutes);
  app.use('/api/appointments', appointmentRoutes);
  app.use('/api/contacts', contactRoutes);
  app.use('/api/checkins', checkinRoutes);
  app.use('/api/alerts', alertRoutes);
  app.use('/api/announcements', announcementRoutes);
  app.use('/api/attendance', attendanceRoutes);
  app.use('/api/notifications', notificationRoutes);

  app.use((_req, res) => {
    res.status(404).json({ error: 'Endpoint not found' });
  });

  app.use((err, _req, res, _next) => {
    console.error('Unhandled API error:', err);
    res.status(500).json({ error: 'Internal server error' });
  });

  return app;
}

async function startServer() {
  const app = createApp();
  const server = app.listen(config.port, config.host, () => {
    console.log(
      `SeniorSync API listening on http://${config.host}:${config.port}`
    );
    console.log(`  Localhost:        http://127.0.0.1:${config.port}/api`);
    console.log(`  Android Emulator: http://10.0.2.2:${config.port}/api`);
    for (const lan of getLanAddresses()) {
      console.log(
        `  LAN (${lan.name}): http://${lan.address}:${config.port}/api`
      );
    }
    console.log('Demo user login:  user@seniorsync.app / SeniorSync2026!');
    console.log('Demo admin login: admin@seniorsync.app / AdminSync2026!');
  });

  // Connect to MongoDB in the background so /api/health answers immediately
  // instead of blocking port 3000 and causing client connection timeouts.
  // When Atlas is not configured/reachable, local persistent storage takes over
  // so registration and login work without any 503 or connection timeout.
  connectMongo(config.mongoUri)
    .then(async (mode) => {
      if (mode === 'local') {
        await seedLocalData();
        console.log(
          'Local storage ready. Set a real MONGODB_URI in backend/.env to use MongoDB Atlas.'
        );
      } else {
        console.log(`Connected to MongoDB at ${config.mongoUri}`);
        await seedDemoUsers();
        console.log('Seeded demo users in MongoDB (if not already present)');
      }
    })
    .catch((err) => {
      console.warn('Database initialization warning:', err.message);
    });

  return server;
}

if (require.main === module) {
  startServer();
}

module.exports = { createApp, startServer };

const express = require('express');
const cors = require('cors');
const config = require('./config');
const { loadDb } = require('./db/store');
const { connectMongo, isMongoConnected } = require('./db/mongo');
const { seedDemoUsers } = require('./db/seedUsers');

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

function createApp() {
  loadDb(); // Ensure local domain seed store is initialized.

  const app = express();
  app.use(cors());
  app.use(express.json({ limit: '1mb' }));

  app.get('/api/health', (_req, res) => {
    res.json({
      status: 'ok',
      service: 'SeniorSync API',
      database: isMongoConnected() ? 'connected' : 'disconnected',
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
  try {
    await connectMongo(config.mongoUri);
    console.log(`Connected to MongoDB at ${config.mongoUri}`);
    await seedDemoUsers();
    console.log('Seeded demo users in MongoDB (if not already present)');
  } catch (err) {
    console.warn(
      'MongoDB connection failed at startup:',
      err.message,
      '\nAuth endpoints will return 503 until MongoDB is reachable.'
    );
  }

  const app = createApp();
  return app.listen(config.port, config.host, () => {
    console.log(
      `SeniorSync API listening on http://${config.host}:${config.port}`
    );
    console.log('Health check: /api/health');
    console.log('Demo user login: user@seniorsync.app / SeniorSync2026!');
    console.log('Demo admin login: admin@seniorsync.app / AdminSync2026!');
  });
}

if (require.main === module) {
  startServer();
}

module.exports = { createApp, startServer };

const express = require('express');
const cors = require('cors');
const config = require('./config');
const { loadDb } = require('./db/store');

const authRoutes = require('./routes/auth');
const dashboardRoutes = require('./routes/dashboard');
const medicationRoutes = require('./routes/medications');
const vitalRoutes = require('./routes/vitals');
const appointmentRoutes = require('./routes/appointments');
const contactRoutes = require('./routes/contacts');
const checkinRoutes = require('./routes/checkins');
const alertRoutes = require('./routes/alerts');

function createApp() {
  loadDb(); // Ensure DB file exists and is seeded on startup.

  const app = express();
  app.use(cors());
  app.use(express.json({ limit: '1mb' }));

  app.get('/api/health', (_req, res) => {
    res.json({
      status: 'ok',
      service: 'SeniorSync API',
      timestamp: new Date().toISOString(),
    });
  });

  app.use('/api/auth', authRoutes);
  app.use('/api/dashboard', dashboardRoutes);
  app.use('/api/medications', medicationRoutes);
  app.use('/api/vitals', vitalRoutes);
  app.use('/api/appointments', appointmentRoutes);
  app.use('/api/contacts', contactRoutes);
  app.use('/api/checkins', checkinRoutes);
  app.use('/api/alerts', alertRoutes);

  app.use((_req, res) => {
    res.status(404).json({ error: 'Endpoint not found' });
  });

  app.use((err, _req, res, _next) => {
    console.error('Unhandled API error:', err);
    res.status(500).json({ error: 'Internal server error' });
  });

  return app;
}

if (require.main === module) {
  const app = createApp();
  app.listen(config.port, config.host, () => {
    console.log(
      `SeniorSync API listening on http://${config.host}:${config.port}`
    );
    console.log('Health check: /api/health');
    console.log('Demo senior login: margaret@seniorsync.app / SeniorSync2026!');
    console.log('Demo caregiver login: david@seniorsync.app / SeniorSync2026!');
  });
}

module.exports = { createApp };

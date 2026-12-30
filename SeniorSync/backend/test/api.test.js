const assert = require('assert');
const http = require('http');
const fs = require('fs');
const path = require('path');

// Use isolated temp DB for tests.
const tempDbPath = path.join(__dirname, 'temp-test-db.json');
if (fs.existsSync(tempDbPath)) fs.unlinkSync(tempDbPath);
process.env.DATA_FILE = tempDbPath;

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
    // 1. Health check
    const health = await request(server, 'GET', '/api/health');
    assert.strictEqual(health.status, 200);
    assert.strictEqual(health.body.status, 'ok');

    // 2. Demo login
    const login = await request(server, 'POST', '/api/auth/login', {
      email: 'margaret@seniorsync.app',
      password: 'SeniorSync2026!',
    });
    assert.strictEqual(login.status, 200);
    assert.ok(login.body.token);
    const token = login.body.token;

    // 3. Dashboard
    const dash = await request(server, 'GET', '/api/dashboard', null, token);
    assert.strictEqual(dash.status, 200);
    assert.strictEqual(dash.body.senior.name, 'Margaret Chen');
    assert.ok(dash.body.summary.medicationsTotal >= 4);

    // 4. Create & toggle medication
    const medCreate = await request(
      server,
      'POST',
      '/api/medications',
      { name: 'Calcium', dosage: '600 mg', timeOfDay: 'Evening', scheduledTime: '19:00' },
      token
    );
    assert.strictEqual(medCreate.status, 201);
    const medId = medCreate.body.medication.id;
    const medToggle = await request(server, 'POST', `/api/medications/${medId}/toggle`, {}, token);
    assert.strictEqual(medToggle.status, 200);
    assert.strictEqual(medToggle.body.medication.takenToday, true);

    // 5. Log vital
    const vital = await request(
      server,
      'POST',
      '/api/vitals',
      { type: 'blood_pressure', value: 118, secondaryValue: 74, notes: 'Test BP' },
      token
    );
    assert.strictEqual(vital.status, 201);
    assert.strictEqual(vital.body.vital.status, 'normal');

    // 6. Trigger and resolve SOS alert
    const alert = await request(server, 'POST', '/api/alerts', { message: 'Test SOS' }, token);
    assert.strictEqual(alert.status, 201);
    assert.ok(alert.body.notifiedCount >= 1);
    const resolve = await request(
      server,
      'PATCH',
      `/api/alerts/${alert.body.alert.id}/resolve`,
      {},
      token
    );
    assert.strictEqual(resolve.status, 200);
    assert.strictEqual(resolve.body.alert.status, 'resolved');

    // 7. Caregiver can view linked senior's data
    const cgLogin = await request(server, 'POST', '/api/auth/login', {
      email: 'david@seniorsync.app',
      password: 'SeniorSync2026!',
    });
    assert.strictEqual(cgLogin.status, 200);
    const cgDash = await request(server, 'GET', '/api/dashboard', null, cgLogin.body.token);
    assert.strictEqual(cgDash.status, 200);
    assert.strictEqual(cgDash.body.senior.name, 'Margaret Chen');

    console.log('ALL BACKEND API TESTS PASSED');
  } finally {
    server.close();
    if (fs.existsSync(tempDbPath)) fs.unlinkSync(tempDbPath);
  }
}

run().catch((err) => {
  console.error('TEST FAILED:', err);
  process.exit(1);
});

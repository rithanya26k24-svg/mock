const fs = require('fs');
const path = require('path');
const config = require('../config');
const { buildSeedData } = require('./seed');

let cache = null;

function ensureDir(filePath) {
  const dir = path.dirname(filePath);
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
}

function loadDb() {
  if (cache) return cache;
  ensureDir(config.dataFile);
  if (!fs.existsSync(config.dataFile)) {
    cache = buildSeedData();
    saveDb(cache);
    return cache;
  }
  try {
    const raw = fs.readFileSync(config.dataFile, 'utf8');
    cache = JSON.parse(raw);
    return cache;
  } catch (err) {
    console.warn('Failed to parse DB file, re-seeding:', err.message);
    cache = buildSeedData();
    saveDb(cache);
    return cache;
  }
}

function saveDb(nextDb) {
  cache = nextDb;
  ensureDir(config.dataFile);
  const tmpFile = `${config.dataFile}.tmp`;
  fs.writeFileSync(tmpFile, JSON.stringify(cache, null, 2), 'utf8');
  fs.renameSync(tmpFile, config.dataFile);
}

function resetDb() {
  const seeded = buildSeedData();
  saveDb(seeded);
  return seeded;
}

module.exports = {
  loadDb,
  saveDb,
  resetDb,
};

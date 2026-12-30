const path = require('path');
require('dotenv').config();

module.exports = {
  port: Number(process.env.PORT) || 3000,
  host: process.env.HOST || '0.0.0.0',
  jwtSecret: process.env.JWT_SECRET || 'seniorsync-local-dev-secret-key-2026',
  dataFile: path.resolve(
    process.cwd(),
    process.env.DATA_FILE || './data/seniorsync-db.json'
  ),
};

const path = require('path');
require('dotenv').config();

module.exports = {
  port: Number(process.env.PORT) || 3000,
  host: process.env.HOST || '0.0.0.0',
  mongoUri:
    process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/seniorsync',
  jwtSecret: process.env.JWT_SECRET || 'seniorsync-local-dev-secret-key-2026',
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '30d',
  bcryptRounds: Number(process.env.BCRYPT_ROUNDS) || 12,
  dataFile: path.resolve(
    process.cwd(),
    process.env.DATA_FILE || './data/seniorsync-db.json'
  ),
};

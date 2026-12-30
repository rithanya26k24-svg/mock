const mongoose = require('mongoose');

let connectingPromise = null;
let listenersAttached = false;
let localFallbackActive = false;

function attachListeners() {
  if (listenersAttached) return;
  listenersAttached = true;

  mongoose.connection.on('connected', () => {
    console.log('[MongoDB] Connection established.');
  });
  mongoose.connection.on('disconnected', () => {
    console.warn('[MongoDB] Connection lost.');
  });
  mongoose.connection.on('error', (err) => {
    console.error('[MongoDB] Connection error:', err.message);
  });
}

function hasPlaceholderCredentials(uri) {
  return !uri || /<[^>]+>/.test(uri) || uri.includes('YOUR_');
}

function activateLocalFallback(reason) {
  if (!localFallbackActive) {
    localFallbackActive = true;
    require('./localDb').activate();
    console.warn(
      `[Database] Using local file-backed storage instead of MongoDB (${reason}).`
    );
  }
  return 'local';
}

async function connectMongo(uri) {
  attachListeners();

  if (mongoose.connection.readyState === 1) {
    return 'mongodb';
  }
  if (connectingPromise) {
    return connectingPromise;
  }

  // Skip Mongoose connection buffering (which hangs requests for up to 8s)
  // when .env still contains placeholder MongoDB Atlas credentials.
  if (hasPlaceholderCredentials(uri)) {
    return activateLocalFallback('MONGODB_URI is not configured');
  }

  mongoose.set('strictQuery', true);
  connectingPromise = mongoose
    .connect(uri, {
      // Compatible with both local MongoDB and MongoDB Atlas (mongodb+srv://).
      serverSelectionTimeoutMS: 5000,
    })
    .then(() => {
      connectingPromise = null;
      localFallbackActive = false;
      return 'mongodb';
    })
    .catch((err) => {
      connectingPromise = null;
      console.warn('[MongoDB] Connection failed:', err.message);
      return activateLocalFallback('MongoDB unreachable');
    });
  return connectingPromise;
}

async function disconnectMongo() {
  if (mongoose.connection.readyState !== 0) {
    await mongoose.disconnect();
  }
  localFallbackActive = false;
}

/** True when either MongoDB or the local persistent fallback is serving data. */
function isMongoConnected() {
  return mongoose.connection.readyState === 1 || localFallbackActive;
}

function getDbMode() {
  if (mongoose.connection.readyState === 1) return 'mongodb';
  return localFallbackActive ? 'local' : 'disconnected';
}

module.exports = {
  connectMongo,
  disconnectMongo,
  isMongoConnected,
  getDbMode,
};

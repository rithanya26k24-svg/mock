const mongoose = require('mongoose');

let connectingPromise = null;
let listenersAttached = false;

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

async function connectMongo(uri) {
  attachListeners();

  if (mongoose.connection.readyState === 1) {
    return mongoose.connection;
  }
  if (connectingPromise) {
    return connectingPromise;
  }

  mongoose.set('strictQuery', true);
  connectingPromise = mongoose
    .connect(uri, {
      // Compatible with both local MongoDB and MongoDB Atlas (mongodb+srv://).
      serverSelectionTimeoutMS: 8000,
    })
    .then((conn) => {
      connectingPromise = null;
      return conn.connection;
    })
    .catch((err) => {
      connectingPromise = null;
      throw err;
    });
  return connectingPromise;
}

async function disconnectMongo() {
  if (mongoose.connection.readyState !== 0) {
    await mongoose.disconnect();
  }
}

function isMongoConnected() {
  return mongoose.connection.readyState === 1;
}

module.exports = {
  connectMongo,
  disconnectMongo,
  isMongoConnected,
};

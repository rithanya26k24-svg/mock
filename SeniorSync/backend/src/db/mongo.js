const mongoose = require('mongoose');

let connectingPromise = null;

async function connectMongo(uri) {
  if (mongoose.connection.readyState === 1) {
    return mongoose.connection;
  }
  if (connectingPromise) {
    return connectingPromise;
  }
  mongoose.set('strictQuery', true);
  connectingPromise = mongoose
    .connect(uri, {
      serverSelectionTimeoutMS: 5000,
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

const { User } = require('../models/User');
const { Notification } = require('../models/Notification');

function safeId(u) {
  return u._id ? u._id.toString() : u.id;
}

async function notifyAllActiveUsers({
  type,
  title,
  message,
  eventId = null,
  scheduledFor = null,
}) {
  try {
    const users = await User.find({});
    const recipients = users.filter(
      (u) => u.active !== false && u.role === 'user'
    );
    if (recipients.length === 0) return;
    await Promise.all(
      recipients.map((u) =>
        Notification.create({
          userId: safeId(u),
          audience: 'user',
          type,
          title,
          message,
          eventId,
          scheduledFor: scheduledFor || new Date(),
          read: false,
        })
      )
    );
  } catch (err) {
    console.warn('Notification fan-out (users) failed:', err.message);
  }
}

async function notifyAllAdmins({ type, title, message, eventId = null }) {
  try {
    const users = await User.find({});
    const admins = users.filter(
      (u) => u.active !== false && u.role === 'admin'
    );
    if (admins.length === 0) return;
    await Promise.all(
      admins.map((a) =>
        Notification.create({
          userId: safeId(a),
          audience: 'admin',
          type,
          title,
          message,
          eventId,
          scheduledFor: new Date(),
          read: false,
        })
      )
    );
  } catch (err) {
    console.warn('Notification fan-out (admins) failed:', err.message);
  }
}

module.exports = { notifyAllActiveUsers, notifyAllAdmins };

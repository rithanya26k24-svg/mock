const mongoose = require('mongoose');

const notificationSchema = new mongoose.Schema(
  {
    userId: {
      type: String,
      required: true,
      index: true,
    },
    audience: {
      type: String,
      enum: ['user', 'admin'],
      default: 'user',
    },
    type: {
      type: String,
      enum: [
        'new_event',
        'event_update',
        'event_reminder',
        'attendance',
        'announcement',
      ],
      default: 'event_reminder',
    },
    title: {
      type: String,
      required: true,
      trim: true,
      maxlength: 160,
    },
    message: {
      type: String,
      required: true,
      trim: true,
      maxlength: 500,
    },
    eventId: {
      type: String,
      default: null,
    },
    scheduledFor: {
      type: Date,
      default: Date.now,
    },
    read: {
      type: Boolean,
      default: false,
      index: true,
    },
  },
  {
    timestamps: true,
    versionKey: false,
  }
);

notificationSchema.methods.toSafeObject = function toSafeObject() {
  const created = this.createdAt || new Date();
  return {
    id: this._id.toString(),
    userId: this.userId,
    audience: this.audience || 'user',
    type: this.type || 'event_reminder',
    title: this.title,
    message: this.message,
    eventId: this.eventId || null,
    scheduledFor: (this.scheduledFor || created).toISOString(),
    read: Boolean(this.read),
    createdAt: created.toISOString(),
  };
};

const Notification =
  mongoose.models.Notification ||
  mongoose.model('Notification', notificationSchema);

module.exports = { Notification };

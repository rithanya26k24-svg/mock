const mongoose = require('mongoose');

const ATTENDANCE_STATUSES = [
  'going',
  'not_going',
  'maybe',
  'present',
  'excused',
  'absent',
];

function normalizeStatus(raw) {
  if (raw === 'present') return 'going';
  if (raw === 'excused') return 'maybe';
  if (raw === 'absent') return 'not_going';
  if (['going', 'not_going', 'maybe'].includes(raw)) return raw;
  return 'going';
}

const attendanceSchema = new mongoose.Schema(
  {
    userId: {
      type: String,
      required: true,
      index: true,
    },
    userName: {
      type: String,
      default: '',
      trim: true,
    },
    eventId: {
      type: String,
      default: null,
      index: true,
    },
    eventTitle: {
      type: String,
      required: true,
      trim: true,
    },
    eventDate: {
      type: Date,
      default: null,
    },
    venue: {
      type: String,
      default: '',
      trim: true,
    },
    date: {
      type: String,
      required: true,
      index: true,
    },
    status: {
      type: String,
      enum: ATTENDANCE_STATUSES,
      default: 'going',
    },
    note: {
      type: String,
      default: '',
      trim: true,
    },
  },
  {
    timestamps: true,
    versionKey: false,
  }
);

// Strictly prevent duplicate attendance registrations for the same user + event.
attendanceSchema.index(
  { userId: 1, eventId: 1 },
  { unique: true, partialFilterExpression: { eventId: { $type: 'string' } } }
);

attendanceSchema.methods.toSafeObject = function toSafeObject() {
  return {
    id: this._id.toString(),
    userId: this.userId,
    userName: this.userName || '',
    eventId: this.eventId || null,
    eventTitle: this.eventTitle,
    eventDate: this.eventDate ? this.eventDate.toISOString() : null,
    venue: this.venue || '',
    date: this.date,
    status: normalizeStatus(this.status),
    note: this.note || '',
    recordedAt: this.updatedAt
      ? this.updatedAt.toISOString()
      : this.createdAt
        ? this.createdAt.toISOString()
        : null,
  };
};

const Attendance =
  mongoose.models.Attendance || mongoose.model('Attendance', attendanceSchema);

module.exports = { Attendance, ATTENDANCE_STATUSES, normalizeStatus };

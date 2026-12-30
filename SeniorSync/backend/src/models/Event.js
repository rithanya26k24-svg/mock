const mongoose = require('mongoose');

const eventSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Event title is required'],
      trim: true,
      maxlength: 140,
    },
    description: {
      type: String,
      default: '',
      trim: true,
      maxlength: 1000,
    },
    provider: {
      type: String,
      default: 'SeniorSync Center',
      trim: true,
    },
    specialty: {
      type: String,
      default: 'Community Event',
      trim: true,
    },
    venueId: {
      type: String,
      default: null,
    },
    venue: {
      type: String,
      default: '',
      trim: true,
      maxlength: 200,
    },
    venueAddress: {
      type: String,
      default: '',
      trim: true,
      maxlength: 300,
    },
    venueNotes: {
      type: String,
      default: '',
      trim: true,
      maxlength: 400,
    },
    venueMapUrl: {
      type: String,
      default: '',
      trim: true,
      maxlength: 500,
    },
    capacity: {
      type: Number,
      default: 50,
      min: [1, 'Capacity must be at least 1'],
      max: [10000, 'Capacity cannot exceed 10000'],
    },
    imageUrl: {
      type: String,
      default: '',
      trim: true,
      maxlength: 500,
    },
    published: {
      type: Boolean,
      default: true,
      index: true,
    },
    dateTime: {
      type: Date,
      required: [true, 'Event dateTime is required'],
      index: true,
    },
    completed: {
      type: Boolean,
      default: false,
    },
    createdBy: {
      type: String,
      default: null,
    },
  },
  {
    timestamps: true,
    versionKey: false,
  }
);

eventSchema.methods.toSafeObject = function toSafeObject() {
  const venueText = this.venue || '';
  const addrText = this.venueAddress || '';
  const descText = this.description || '';
  const query = [venueText, addrText].filter(Boolean).join(', ');
  const fallbackMap = query
    ? `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(query)}`
    : '';
  return {
    id: this._id.toString(),
    title: this.title,
    description: descText,
    notes: descText,
    provider: this.provider || 'SeniorSync Center',
    specialty: this.specialty || 'Community Event',
    venueId: this.venueId || null,
    venue: venueText,
    location: venueText,
    venueAddress: addrText,
    venueNotes: this.venueNotes || '',
    venueMapUrl: this.venueMapUrl || fallbackMap,
    capacity: this.capacity ?? 50,
    imageUrl: this.imageUrl || '',
    published: this.published !== false,
    dateTime: this.dateTime ? this.dateTime.toISOString() : null,
    completed: Boolean(this.completed),
    createdBy: this.createdBy || null,
    createdAt: this.createdAt ? this.createdAt.toISOString() : null,
  };
};

const Event = mongoose.models.Event || mongoose.model('Event', eventSchema);

module.exports = { Event };

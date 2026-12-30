const mongoose = require('mongoose');

const venueSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Venue name is required'],
      trim: true,
      maxlength: 140,
    },
    address: {
      type: String,
      required: [true, 'Venue address is required'],
      trim: true,
      maxlength: 250,
    },
    city: {
      type: String,
      default: '',
      trim: true,
      maxlength: 100,
    },
    notes: {
      type: String,
      default: '',
      trim: true,
      maxlength: 400,
    },
    capacity: {
      type: Number,
      default: 50,
      min: 1,
      max: 10000,
    },
    latitude: {
      type: Number,
      default: null,
    },
    longitude: {
      type: Number,
      default: null,
    },
    mapUrl: {
      type: String,
      default: '',
      trim: true,
      maxlength: 500,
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

venueSchema.methods.toSafeObject = function toSafeObject() {
  const queryParts = [this.name, this.address, this.city]
    .filter(Boolean)
    .join(', ');
  const fallbackMapUrl = queryParts
    ? `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(queryParts)}`
    : '';
  return {
    id: this._id.toString(),
    name: this.name,
    address: this.address,
    city: this.city || '',
    notes: this.notes || '',
    capacity: this.capacity ?? 50,
    latitude: this.latitude ?? null,
    longitude: this.longitude ?? null,
    mapUrl: this.mapUrl || fallbackMapUrl,
    createdBy: this.createdBy || null,
    createdAt: this.createdAt ? this.createdAt.toISOString() : null,
  };
};

const Venue = mongoose.models.Venue || mongoose.model('Venue', venueSchema);

module.exports = { Venue };

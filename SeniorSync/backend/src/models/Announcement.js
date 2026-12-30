const mongoose = require('mongoose');

const announcementSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Announcement title is required'],
      trim: true,
      maxlength: 140,
    },
    message: {
      type: String,
      required: [true, 'Announcement message is required'],
      trim: true,
      maxlength: 1500,
    },
    category: {
      type: String,
      default: 'General',
      trim: true,
    },
    priority: {
      type: String,
      enum: ['info', 'important'],
      default: 'info',
    },
    pinned: {
      type: Boolean,
      default: false,
    },
    published: {
      type: Boolean,
      default: true,
      index: true,
    },
    date: {
      type: Date,
      default: Date.now,
    },
    author: {
      type: String,
      default: 'SeniorSync Team',
      trim: true,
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

announcementSchema.methods.toSafeObject = function toSafeObject() {
  const effectiveDate = this.date || this.createdAt || new Date();
  return {
    id: this._id.toString(),
    title: this.title,
    message: this.message,
    category: this.category || 'General',
    priority: this.priority || 'info',
    pinned: Boolean(this.pinned),
    published: this.published !== false,
    date: effectiveDate.toISOString(),
    author: this.author || 'SeniorSync Team',
    createdBy: this.createdBy || null,
    createdAt: this.createdAt
      ? this.createdAt.toISOString()
      : effectiveDate.toISOString(),
  };
};

const Announcement =
  mongoose.models.Announcement ||
  mongoose.model('Announcement', announcementSchema);

module.exports = { Announcement };

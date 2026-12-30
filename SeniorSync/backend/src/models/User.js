const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const config = require('../config');

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

const userSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Name is required'],
      trim: true,
      minlength: [2, 'Name must be at least 2 characters'],
      maxlength: [100, 'Name cannot exceed 100 characters'],
    },
    email: {
      type: String,
      required: [true, 'Email is required'],
      unique: true,
      lowercase: true,
      trim: true,
      match: [EMAIL_REGEX, 'Please provide a valid email address'],
      index: true,
    },
    passwordHash: {
      type: String,
      required: [true, 'Password hash is required'],
      select: false,
    },
    role: {
      type: String,
      enum: ['senior', 'caregiver'],
      default: 'senior',
    },
    phone: {
      type: String,
      default: '',
      trim: true,
    },
    age: {
      type: Number,
      default: null,
      min: 1,
      max: 130,
    },
    bloodType: {
      type: String,
      default: '',
      trim: true,
    },
    medicalNotes: {
      type: String,
      default: '',
      trim: true,
    },
    linkedSeniorId: {
      type: String,
      default: null,
    },
  },
  {
    timestamps: true,
    versionKey: false,
  }
);

userSchema.statics.hashPassword = async function hashPassword(plainPassword) {
  return bcrypt.hash(String(plainPassword), config.bcryptRounds);
};

userSchema.methods.comparePassword = async function comparePassword(
  plainPassword
) {
  if (!this.passwordHash) {
    throw new Error('passwordHash not loaded on User document');
  }
  return bcrypt.compare(String(plainPassword), this.passwordHash);
};

userSchema.methods.toSafeObject = function toSafeObject() {
  return {
    id: this._id.toString(),
    name: this.name,
    email: this.email,
    role: this.role,
    phone: this.phone || '',
    age: this.age ?? null,
    bloodType: this.bloodType || '',
    medicalNotes: this.medicalNotes || '',
    linkedSeniorId: this.linkedSeniorId || null,
    createdAt: this.createdAt ? this.createdAt.toISOString() : null,
    updatedAt: this.updatedAt ? this.updatedAt.toISOString() : null,
  };
};

// Guarantee passwordHash is never accidentally serialized.
userSchema.set('toJSON', {
  transform: (_doc, ret) => {
    ret.id = ret._id.toString();
    delete ret._id;
    delete ret.__v;
    delete ret.passwordHash;
    return ret;
  },
});

const User = mongoose.models.User || mongoose.model('User', userSchema);

module.exports = { User, EMAIL_REGEX };

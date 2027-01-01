import mongoose from 'mongoose';

const oneTimeCodeSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  purpose: { type: String, enum: ['verify-email', 'reset-password'], required: true },
  codeHash: { type: String, required: true },
  attempts: { type: Number, default: 0 },
  sentAt: { type: Date, required: true },
  expiresAt: { type: Date, required: true },
});

oneTimeCodeSchema.index({ user: 1, purpose: 1 }, { unique: true });
oneTimeCodeSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

export const OneTimeCode = mongoose.model('OneTimeCode', oneTimeCodeSchema);

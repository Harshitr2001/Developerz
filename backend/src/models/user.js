import mongoose from 'mongoose';

const userSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    email: { type: String, required: true, unique: true, lowercase: true, trim: true },
    password: { type: String, required: true, select: false },
    // Accounts created before email checks existed have no value here and may still log in.
    verified: Boolean,
    // Raised on a password reset, which ends every older session.
    sessionVersion: { type: Number, default: 0 },
    bio: { type: String, default: '' },
    skills: { type: [String], index: true },
    github: { type: String, default: '' },
    linkedin: { type: String, default: '' },
    twitter: { type: String, default: '' },
    website: { type: String, default: '' },
    image: { type: String, default: '' },
    // Where the picture is stored, so it can be deleted when it is replaced.
    imageId: String,
    // Followers are found by looking up this list, so a follow is a single write.
    following: { type: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }], index: true },
  },
  { timestamps: true },
);

userSchema.index({ createdAt: -1 });

export const User = mongoose.model('User', userSchema);

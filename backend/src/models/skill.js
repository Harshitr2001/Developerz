import mongoose from 'mongoose';

/** Compares text without regard to upper and lower case. */
export const ignoreCase = { locale: 'en', strength: 2 };

const skillSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    addedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  },
  { timestamps: true },
);

skillSchema.index({ name: 1 }, { unique: true, collation: ignoreCase });

export const Skill = mongoose.model('Skill', skillSchema);

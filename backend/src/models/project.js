import mongoose from 'mongoose';

const voters = [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }];

const projectSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    about: { type: String, required: true, trim: true },
    codeUrl: { type: String, default: '' },
    liveUrl: { type: String, default: '' },
    techStacksUsed: [String],
    image: { type: String, default: '' },
    imageId: String,
    developer: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    upvotes: voters,
    downvotes: voters,
  },
  { timestamps: true },
);

projectSchema.index({ createdAt: -1 });

export const Project = mongoose.model('Project', projectSchema);

import mongoose from 'mongoose';
import { config } from './config.js';
import { OneTimeCode } from './models/oneTimeCode.js';
import { Project } from './models/project.js';
import { Skill } from './models/skill.js';
import { User } from './models/user.js';

/** Connects and waits for the indexes, because unique emails depend on them. */
export const connectDatabase = async () => {
  await mongoose.connect(config.dbUrl, { serverSelectionTimeoutMS: 5000 });
  await Promise.all([User, Project, Skill, OneTimeCode].map((model) => model.init()));
};

export const disconnectDatabase = () => mongoose.disconnect();

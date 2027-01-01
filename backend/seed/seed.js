import fs from 'node:fs/promises';
import path from 'node:path';
import bcrypt from 'bcryptjs';
import { config } from '../src/config.js';
import { connectDatabase, disconnectDatabase } from '../src/database.js';
import { Project } from '../src/models/project.js';
import { Skill } from '../src/models/skill.js';
import { User } from '../src/models/user.js';
import { deleteImage, saveImage } from '../src/services/images.js';
import { DEMO_EMAIL_DOMAIN, DEMO_PASSWORD, developers, projects } from './data.js';

const isLocalDatabase = /^mongodb:\/\/(127\.0\.0\.1|localhost)(:\d+)?\//.test(config.dbUrl);

if (config.isProduction || config.cloudinary || !isLocalDatabase) {
  console.error(
    'The demo data is for local use only. It needs NODE_ENV=development, a local MongoDB and no Cloudinary keys.',
  );
  process.exit(1);
}

/** One item per day, so the newest-first lists always look the same. */
const daysAgo = (days) => new Date(Date.now() - days * 24 * 60 * 60 * 1000);

const loadPicture = async (fileName) =>
  fileName
    ? saveImage({ buffer: await fs.readFile(path.join(import.meta.dirname, 'images', fileName)) })
    : {};

/** Removes the demo accounts and their projects, and leaves everything else alone. */
const removeOldDemoData = async () => {
  const oldUsers = await User.find({ email: { $regex: `@${DEMO_EMAIL_DOMAIN}$` } });
  const ids = oldUsers.map((user) => user._id);
  const oldProjects = await Project.find({ developer: { $in: ids } });

  await Promise.all([...oldUsers, ...oldProjects].map((item) => deleteImage(item.imageId)));
  await Project.deleteMany({ developer: { $in: ids } });
  await Project.updateMany({}, { $pull: { upvotes: { $in: ids }, downvotes: { $in: ids } } });
  await User.updateMany({}, { $pull: { following: { $in: ids } } });
  await User.deleteMany({ _id: { $in: ids } });
};

const createDevelopers = async () => {
  const password = await bcrypt.hash(DEMO_PASSWORD, 12);
  const users = {};
  for (const [index, { key, picture, follows, ...fields }] of developers.entries()) {
    users[key] = await User.create({
      ...fields,
      ...(await loadPicture(picture)),
      email: `${key}@${DEMO_EMAIL_DOMAIN}`,
      password,
      verified: true,
      createdAt: daysAgo(developers.length - index),
      github: `https://example.com/${key}/code`,
      linkedin: `https://example.com/${key}/work`,
      twitter: `https://example.com/${key}/posts`,
      website: `https://example.com/${key}`,
    });
  }
  for (const { key, follows } of developers) {
    await users[key].set({ following: follows.map((name) => users[name]._id) }).save();
  }
  return users;
};

const createProjects = async (users) => {
  const idsOf = (keys) => keys.map((key) => users[key]._id);
  for (const [index, item] of projects.entries()) {
    const { picture, developer, upvotes, downvotes, ...fields } = item;
    const slug = fields.name.toLowerCase();
    await Project.create({
      ...fields,
      ...(await loadPicture(picture)),
      codeUrl: `https://example.com/${slug}/code`,
      liveUrl: `https://example.com/${slug}`,
      developer: users[developer]._id,
      createdAt: daysAgo(projects.length - index),
      upvotes: idsOf(upvotes),
      downvotes: idsOf(downvotes),
    });
  }
};

const addMissingSkills = async () => {
  const names = new Set(
    [...developers.map((item) => item.skills), ...projects.map((item) => item.techStacksUsed)].flat(),
  );
  for (const name of names) {
    await Skill.updateOne({ name }, { $setOnInsert: { name } }, { upsert: true });
  }
};

await connectDatabase();
await removeOldDemoData();
await createProjects(await createDevelopers());
await addMissingSkills();
await disconnectDatabase();

console.log(`Added ${developers.length} developers and ${projects.length} projects.`);
console.log(`Log in as asha@${DEMO_EMAIL_DOMAIN} with the password ${DEMO_PASSWORD}`);

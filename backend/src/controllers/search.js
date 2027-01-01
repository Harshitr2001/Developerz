import { Project } from '../models/project.js';
import { User } from '../models/user.js';
import { toDeveloperFor, toProjectFor } from '../services/presenters.js';
import { PAGE_SIZE, withDeveloper } from '../services/queries.js';

const escapeRegex = (value) => value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

export const search = async (req, res) => {
  const contains = { $regex: escapeRegex(req.valid.q), $options: 'i' };
  const newestFirst = { createdAt: -1 };

  const [developers, projects] = await Promise.all([
    User.find({ verified: { $ne: false }, $or: [{ name: contains }, { skills: contains }] })
      .sort(newestFirst)
      .limit(PAGE_SIZE),
    withDeveloper(Project.find({ $or: [{ name: contains }, { techStacksUsed: contains }] }))
      .sort(newestFirst)
      .limit(PAGE_SIZE),
  ]);

  res.json({
    developers: developers.map(toDeveloperFor(req.user)),
    projects: projects.map(toProjectFor(req.user)),
  });
};

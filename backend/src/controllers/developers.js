import { HttpError } from '../middleware/errors.js';
import { Project } from '../models/project.js';
import { ignoreCase } from '../models/skill.js';
import { User } from '../models/user.js';
import { toDeveloperFor, toProjectFor } from '../services/presenters.js';
import { PAGE_SIZE, withDeveloper } from '../services/queries.js';

// Accounts that never confirmed their email stay hidden.
const visible = { verified: { $ne: false } };

const findDeveloper = async (id) => {
  const developer = await User.findOne({ _id: id, ...visible });
  if (!developer) throw new HttpError(404, 'Developer not found');
  return developer;
};

export const listDevelopers = async (req, res) => {
  const { skill } = req.valid;
  const developers = await User.find(skill ? { ...visible, skills: skill } : visible)
    .collation(ignoreCase)
    .sort({ createdAt: -1 })
    .limit(PAGE_SIZE);
  res.json(developers.map(toDeveloperFor(req.user)));
};

export const getDeveloper = async (req, res) => {
  const developer = await findDeveloper(req.params.id);
  const followers = await User.countDocuments({ following: developer._id });
  res.json({
    ...toDeveloperFor(req.user)(developer),
    followers,
    following: developer.following.length,
  });
};

export const listProjectsOf = async (req, res) => {
  const projects = await withDeveloper(Project.find({ developer: req.params.id })).sort({
    createdAt: -1,
  });
  res.json(projects.map(toProjectFor(req.user)));
};

export const listFollowers = async (req, res) => {
  const followers = await User.find({ following: req.params.id }).sort({ name: 1 });
  res.json(followers.map(toDeveloperFor(req.user)));
};

export const listFollowing = async (req, res) => {
  const developer = await findDeveloper(req.params.id);
  const following = await User.find({ _id: { $in: developer.following } }).sort({ name: 1 });
  res.json(following.map(toDeveloperFor(req.user)));
};

export const follow = async (req, res) => {
  const developer = await findDeveloper(req.params.id);
  if (developer._id.equals(req.user._id)) throw new HttpError(400, 'You cannot follow yourself');
  await User.updateOne({ _id: req.user._id }, { $addToSet: { following: developer._id } });
  res.json({ isFollowing: true });
};

export const unfollow = async (req, res) => {
  await User.updateOne({ _id: req.user._id }, { $pull: { following: req.params.id } });
  res.json({ isFollowing: false });
};

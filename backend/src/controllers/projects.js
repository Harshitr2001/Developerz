import { HttpError } from '../middleware/errors.js';
import { Project } from '../models/project.js';
import { deleteImage, saveImage } from '../services/images.js';
import { toProjectFor } from '../services/presenters.js';
import { PAGE_SIZE, withDeveloper } from '../services/queries.js';

const notFound = () => new HttpError(404, 'Project not found');

/** Puts the project in req.project, if it exists and belongs to the logged-in developer. */
export const requireOwnProject = async (req, res, next) => {
  const project = await Project.findById(req.params.id);
  if (!project) throw notFound();
  if (!project.developer.equals(req.user._id)) {
    throw new HttpError(403, 'Only the developer who added this project can change it');
  }
  req.project = project;
  next();
};

export const listProjects = async (req, res) => {
  const projects = await withDeveloper(Project.find())
    .sort({ createdAt: -1 })
    .limit(PAGE_SIZE);
  res.json(projects.map(toProjectFor(req.user)));
};

export const getProject = async (req, res) => {
  const project = await withDeveloper(Project.findById(req.params.id));
  if (!project) throw notFound();
  res.json(toProjectFor(req.user)(project));
};

/** Saves a new or changed project, and never leaves an unused picture behind. */
const saveProject = async (project, req) => {
  const oldImageId = project.imageId;
  const picture = await saveImage(req.file);
  try {
    await project.set({ ...req.valid, ...picture }).save();
  } catch (error) {
    await deleteImage(picture.imageId);
    throw error;
  }
  if (picture.imageId) await deleteImage(oldImageId);
  await project.populate('developer', 'name');
  return toProjectFor(req.user)(project);
};

export const createProject = async (req, res) => {
  res.status(201).json(await saveProject(new Project({ developer: req.user._id }), req));
};

export const updateProject = async (req, res) => {
  res.json(await saveProject(req.project, req));
};

export const deleteProject = async (req, res) => {
  await req.project.deleteOne();
  await deleteImage(req.project.imageId);
  res.status(204).end();
};

/** One update adds the vote and removes the opposite one, so nobody can hold two votes. */
export const voteOnProject = async (req, res) => {
  const [add, remove] =
    req.valid.vote === 'up' ? ['upvotes', 'downvotes'] : ['downvotes', 'upvotes'];
  const project = await withDeveloper(
    Project.findByIdAndUpdate(
      req.params.id,
      { $addToSet: { [add]: req.user._id }, $pull: { [remove]: req.user._id } },
      { returnDocument: 'after' },
    ),
  );
  if (!project) throw notFound();
  res.json(toProjectFor(req.user)(project));
};

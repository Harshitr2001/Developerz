import { Router } from 'express';
import * as projects from '../controllers/projects.js';
import { loadUser, requireUser } from '../middleware/auth.js';
import { readImage } from '../middleware/upload.js';
import { checkId, validate } from '../middleware/validate.js';
import { projectSchema, projectUpdateSchema, voteSchema } from '../validation/schemas.js';

export const projectRoutes = Router();

projectRoutes.param('id', checkId);

projectRoutes
  .route('/')
  .get(loadUser, projects.listProjects)
  .post(requireUser, readImage, validate(projectSchema), projects.createProject);

projectRoutes
  .route('/:id')
  .get(loadUser, projects.getProject)
  .patch(
    requireUser,
    projects.requireOwnProject,
    readImage,
    validate(projectUpdateSchema),
    projects.updateProject,
  )
  .delete(requireUser, projects.requireOwnProject, projects.deleteProject);

projectRoutes.put('/:id/vote', requireUser, validate(voteSchema), projects.voteOnProject);

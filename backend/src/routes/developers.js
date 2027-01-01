import { Router } from 'express';
import * as developers from '../controllers/developers.js';
import { loadUser, requireUser } from '../middleware/auth.js';
import { checkId, validate } from '../middleware/validate.js';
import { skillFilterSchema } from '../validation/schemas.js';

export const developerRoutes = Router();

developerRoutes.param('id', checkId);

developerRoutes.get('/', loadUser, validate(skillFilterSchema, 'query'), developers.listDevelopers);
developerRoutes.get('/:id', loadUser, developers.getDeveloper);
developerRoutes.get('/:id/projects', loadUser, developers.listProjectsOf);
developerRoutes.get('/:id/followers', loadUser, developers.listFollowers);
developerRoutes.get('/:id/following', loadUser, developers.listFollowing);
developerRoutes
  .route('/:id/follow')
  .put(requireUser, developers.follow)
  .delete(requireUser, developers.unfollow);

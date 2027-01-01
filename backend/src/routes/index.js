import { Router } from 'express';
import { getAccount, updateAccount } from '../controllers/account.js';
import { search } from '../controllers/search.js';
import { addSkill, listSkills } from '../controllers/skills.js';
import { loadUser, requireUser } from '../middleware/auth.js';
import { readImage } from '../middleware/upload.js';
import { validate } from '../middleware/validate.js';
import { profileSchema, searchSchema, skillSchema } from '../validation/schemas.js';
import { authRoutes } from './auth.js';
import { developerRoutes } from './developers.js';
import { projectRoutes } from './projects.js';

export const apiRoutes = Router();

apiRoutes.use('/auth', authRoutes);
apiRoutes.use('/developers', developerRoutes);
apiRoutes.use('/projects', projectRoutes);

apiRoutes
  .route('/me')
  .all(requireUser)
  .get(getAccount)
  .patch(readImage, validate(profileSchema), updateAccount);

apiRoutes.get('/search', loadUser, validate(searchSchema, 'query'), search);

apiRoutes.get('/skills', listSkills);
apiRoutes.post('/skills', requireUser, validate(skillSchema), addSkill);
